import argparse
import importlib.util
import io
import threading
from collections.abc import AsyncIterator
from contextlib import asynccontextmanager
from pathlib import Path
from typing import Any

import uvicorn
from fastapi import FastAPI, HTTPException, Request, UploadFile
from fastapi.responses import JSONResponse, Response
from PIL import Image, UnidentifiedImageError
from starlette.middleware.base import RequestResponseEndpoint

MAX_BODY_BYTES = 20 * 1024 * 1024
MAX_PIXELS = 36_000_000
FORMATS = ["PNG", "JPEG", "WEBP"]
UNREADABLE = (OSError, SyntaxError, ValueError, EOFError)
CHECKPOINT_LAYERS = "encoder.layer."
NESTED_LAYERS = "encoder.model.layer."


def nest_encoder_layers(checkpoint: dict[str, Any]) -> dict[str, Any]:
    return {
        NESTED_LAYERS + key.removeprefix(CHECKPOINT_LAYERS) if key.startswith(CHECKPOINT_LAYERS) else key: value
        for key, value in checkpoint.items()
    }


def load_nested_encoder(segmentation: type) -> type:
    # transformers 5.4 moved the layers of DINOv3ViTModel under .model, ben3.pth keeps them at encoder.layer.
    class NestedEncoder(segmentation):
        def load_state_dict(self, state_dict: dict[str, Any], strict: bool = True, assign: bool = False) -> Any:
            return super().load_state_dict(nest_encoder_layers(state_dict), strict, assign)

    return NestedEncoder


class Engine:
    def __init__(self, model_dir: Path) -> None:
        spec = importlib.util.spec_from_file_location("ben3", model_dir / "ben3.py")
        if spec is None or spec.loader is None:
            raise RuntimeError(f"cannot load ben3.py from {model_dir}")
        module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)
        module.DPTSegmentation = load_nested_encoder(module.DPTSegmentation)
        self.model = module.BEN3(str(model_dir / "ben3.pth"), device="cuda")
        self.lock = threading.Lock()

    def cut_out(self, image: Image.Image) -> Image.Image:
        # Only inference() is called. The video methods of ben3.py run ffmpeg and write next to their input.
        with self.lock:
            foreground: Image.Image
            foreground, _mask = self.model.inference(image)
        return foreground


def decode(upload: UploadFile) -> Image.Image:
    try:
        image = Image.open(upload.file, formats=FORMATS)
    except UnidentifiedImageError as error:
        raise HTTPException(415, "image must be a readable PNG, JPEG or WebP") from error
    except Image.DecompressionBombError as error:
        raise HTTPException(413, f"image has more than {MAX_PIXELS} pixels") from error
    except UNREADABLE as error:
        raise HTTPException(400, f"image is not readable: {error}") from error
    if image.width * image.height > MAX_PIXELS:
        raise HTTPException(413, f"image has more than {MAX_PIXELS} pixels")
    try:
        return image.convert("RGB")
    except UNREADABLE as error:
        raise HTTPException(400, f"image is not readable: {error}") from error


def encode(image: Image.Image) -> bytes:
    buffer = io.BytesIO()
    image.save(buffer, format="PNG")
    return buffer.getvalue()


def create_app(model_dir: Path) -> FastAPI:
    @asynccontextmanager
    async def lifespan(app: FastAPI) -> AsyncIterator[None]:
        app.state.engine = Engine(model_dir)
        yield

    app = FastAPI(lifespan=lifespan)

    @app.middleware("http")
    async def limit_body(request: Request, call_next: RequestResponseEndpoint) -> Response:
        if request.method == "POST":
            declared = request.headers.get("content-length", "")
            if not declared.isdigit():
                return JSONResponse({"detail": "Content-Length is required"}, status_code=411)
            if int(declared) > MAX_BODY_BYTES:
                return JSONResponse({"detail": f"body is larger than {MAX_BODY_BYTES} bytes"}, status_code=413)
        return await call_next(request)

    @app.get("/health")
    def health() -> dict[str, str]:
        return {"status": "ok"}

    @app.post("/v1/images/background-removal")
    def background_removal(image: UploadFile, request: Request) -> Response:
        cutout = request.app.state.engine.cut_out(decode(image))
        return Response(encode(cutout), media_type="image/png")

    return app


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--model-dir", type=Path, required=True)
    parser.add_argument("--port", type=int, required=True)
    args = parser.parse_args()
    uvicorn.run(create_app(args.model_dir), host="127.0.0.1", port=args.port)
