import argparse
import base64
import binascii
import io
import re
import threading
from contextlib import asynccontextmanager
from typing import Any, Literal

import numpy as np
import torch
import uvicorn
from fastapi import FastAPI, HTTPException, Request
from PIL import Image
from pydantic import BaseModel
from transformers import AutoImageProcessor, AutoModel, AutoTokenizer

MAX_TEXT_TOKENS = 8192
DATA_IMAGE_URL = re.compile(r"data:image/[A-Za-z0-9.+-]+;base64,(?P<payload>.*)", re.DOTALL)


class EmbeddingRequest(BaseModel):
    model: str
    input: str | list[str | dict[str, Any]]
    encoding_format: Literal["float", "base64"] = "float"
    dimensions: None = None


class Engine:
    def __init__(self, model_dir: str) -> None:
        self.tokenizer = AutoTokenizer.from_pretrained(model_dir)
        self.processor = AutoImageProcessor.from_pretrained(model_dir, trust_remote_code=True)
        self.model = (
            AutoModel.from_pretrained(model_dir, trust_remote_code=True, dtype=torch.bfloat16)
            .eval()
            .to("cuda")
        )
        self.lock = threading.Lock()

    def embed_texts(self, texts: list[str]) -> tuple[np.ndarray, int]:
        batch = self.tokenizer(texts, padding=True, return_tensors="pt")
        if batch.input_ids.shape[1] > MAX_TEXT_TOKENS:
            raise ValueError(f"input is longer than {MAX_TEXT_TOKENS} tokens")
        with self.lock, torch.inference_mode():
            vectors = self.model.get_text_features(batch.input_ids.to("cuda"), batch.attention_mask.to("cuda"))
        return vectors.cpu().numpy(), int(batch.attention_mask.sum())

    def embed_images(self, images: list[Image.Image]) -> np.ndarray:
        pixels = [p.to(device="cuda", dtype=torch.bfloat16) for p in self.processor(images)["pixel_values"]]
        with self.lock, torch.inference_mode():
            return self.model.get_image_features(pixels).cpu().numpy()


def decode_image(image_url: Any) -> Image.Image:
    url = image_url.get("url") if isinstance(image_url, dict) else None
    match = DATA_IMAGE_URL.fullmatch(url) if isinstance(url, str) else None
    if match is None:
        raise HTTPException(400, "image_url.url must be a base64 data:image/... URL, remote URLs are not fetched")
    try:
        image = Image.open(io.BytesIO(base64.b64decode(match["payload"], validate=True)))
        image.load()
    except (binascii.Error, OSError, Image.DecompressionBombError) as error:
        raise HTTPException(400, f"image_url.url is not a readable image: {error}") from error
    return image


def parse_item(item: str | dict[str, Any]) -> tuple[Literal["text", "image"], str | Image.Image]:
    if isinstance(item, str):
        return "text", item
    kind = item.get("type")
    if kind == "text" and isinstance(item.get("text"), str):
        return "text", item["text"]
    if kind == "image_url":
        return "image", decode_image(item.get("image_url"))
    raise HTTPException(400, f"unsupported input item {kind!r}, expected a string, text or image_url")


def encode(vector: np.ndarray, encoding_format: str) -> list[float] | str:
    if encoding_format == "base64":
        return base64.b64encode(vector.astype("<f4").tobytes()).decode("ascii")
    return vector.tolist()


def create_app(model_dir: str) -> FastAPI:
    @asynccontextmanager
    async def lifespan(app: FastAPI):
        app.state.engine = Engine(model_dir)
        yield

    app = FastAPI(lifespan=lifespan)

    @app.get("/health")
    def health() -> dict[str, str]:
        return {"status": "ok"}

    @app.post("/v1/embeddings")
    def embeddings(body: EmbeddingRequest, request: Request) -> dict[str, Any]:
        engine = request.app.state.engine
        items = [body.input] if isinstance(body.input, str) else body.input
        if not items:
            raise HTTPException(400, "input must not be empty")
        parsed = [parse_item(item) for item in items]

        vectors: dict[int, np.ndarray] = {}
        tokens = 0
        try:
            for kind in ("text", "image"):
                positions = [i for i, (k, _) in enumerate(parsed) if k == kind]
                if not positions:
                    continue
                values = [parsed[i][1] for i in positions]
                if kind == "text":
                    result, tokens = engine.embed_texts(values)
                else:
                    result = engine.embed_images(values)
                for position, vector in zip(positions, result, strict=True):
                    vectors[position] = vector
        except ValueError as error:
            raise HTTPException(400, str(error)) from error

        return {
            "object": "list",
            "model": body.model,
            "data": [
                {"object": "embedding", "index": i, "embedding": encode(vectors[i], body.encoding_format)}
                for i in range(len(parsed))
            ],
            "usage": {"prompt_tokens": tokens, "total_tokens": tokens},
        }

    return app


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--model-dir", required=True)
    parser.add_argument("--port", type=int, required=True)
    args = parser.parse_args()
    uvicorn.run(create_app(args.model_dir), host="127.0.0.1", port=args.port)
