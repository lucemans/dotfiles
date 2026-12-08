import argparse
import ctypes
import io
import json
import math
import re
import threading
from collections.abc import AsyncIterator
from contextlib import asynccontextmanager
from pathlib import Path
from typing import Any

import uvicorn
from fastapi import FastAPI, HTTPException, Request, UploadFile
from fastapi.responses import JSONResponse, Response
from PIL import Image, ImageOps, UnidentifiedImageError
from starlette.middleware.base import RequestResponseEndpoint

MAX_BODY_BYTES = 20 * 1024 * 1024
MAX_PIXELS = 36_000_000
FORMATS = ["PNG", "JPEG", "WEBP"]
UNREADABLE = (OSError, SyntaxError, ValueError, EOFError)
OUTPUT_BYTES = 16 * 1024 * 1024
VISION_MODEL = 4
OPTIONS = json.dumps({"sections": ["objects"]}).encode()
BOX_SCALE = 1000.0
# The engine sometimes prints a detection score as a bare nan or -nan, which is not JSON.
NON_FINITE = re.compile(r'"(?:[^"\\]|\\.)*"|-?(?:nan|inf)\b')


def finite_number(value: Any) -> float | None:
    if isinstance(value, bool) or not isinstance(value, (int, float)) or not math.isfinite(value):
        return None
    return float(value)


def to_box(value: Any) -> list[float] | None:
    if not isinstance(value, list) or len(value) != 4:
        return None
    numbers = [finite_number(number) for number in value]
    if any(number is None for number in numbers):
        return None
    x0, y0, x1, y1 = (min(max(number, 0.0), BOX_SCALE) for number in numbers if number is not None)
    return [x0, y0, x1, y1] if x1 > x0 and y1 > y0 else None


def to_objects(record: dict[str, Any]) -> list[dict[str, Any]]:
    objects = []
    for item in record.get("objects") or []:
        if not isinstance(item, dict) or not isinstance(item.get("name"), str):
            continue
        box = to_box(item.get("bbox"))
        if box is not None:
            objects.append({"label": item["name"], "score": finite_number(item.get("score")), "box": box})
    return objects


class Engine:
    def __init__(self, library: Path, weights: Path) -> None:
        lib = ctypes.CDLL(str(library))
        lib.cactus_load.argtypes = [ctypes.c_char_p, ctypes.c_uint64]
        lib.cactus_load.restype = ctypes.c_int
        lib.cactus_models.restype = ctypes.c_int
        lib.cactus_last_error.restype = ctypes.c_char_p
        lib.cactus_describe.argtypes = [
            ctypes.c_char_p,
            ctypes.c_int,
            ctypes.c_int,
            ctypes.c_char_p,
            ctypes.c_char_p,
            ctypes.c_char_p,
            ctypes.c_char_p,
            ctypes.c_int,
        ]
        lib.cactus_describe.restype = ctypes.c_int
        archive = weights.read_bytes()
        if lib.cactus_load(archive, len(archive)) < 0:
            raise RuntimeError(lib.cactus_last_error().decode("utf-8", "replace"))
        if not lib.cactus_models() & VISION_MODEL:
            raise RuntimeError(f"{weights} is not a Mirage archive")
        self.lib = lib
        self.output = ctypes.create_string_buffer(OUTPUT_BYTES)
        self.lock = threading.Lock()

    def find_objects(self, image: Image.Image) -> list[dict[str, Any]]:
        with self.lock:
            code = self.lib.cactus_describe(
                image.tobytes(), image.width, image.height, OPTIONS, None, None, self.output, len(self.output)
            )
            if code < 0:
                raise RuntimeError(self.lib.cactus_last_error().decode("utf-8", "replace"))
            raw = self.output.value.decode("utf-8")
        text = NON_FINITE.sub(lambda match: match.group(0) if match.group(0).startswith('"') else "null", raw)
        return to_objects(json.loads(text))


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
        return ImageOps.exif_transpose(image).convert("RGB")
    except UNREADABLE as error:
        raise HTTPException(400, f"image is not readable: {error}") from error


def create_app(library: Path, weights: Path) -> FastAPI:
    @asynccontextmanager
    async def lifespan(app: FastAPI) -> AsyncIterator[None]:
        app.state.engine = Engine(library, weights)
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

    @app.post("/v1/images/objects")
    def objects(image: UploadFile, request: Request) -> dict[str, list[dict[str, Any]]]:
        return {"objects": request.app.state.engine.find_objects(decode(image))}

    return app


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--library", type=Path, required=True)
    parser.add_argument("--weights", type=Path, required=True)
    parser.add_argument("--port", type=int, required=True)
    args = parser.parse_args()
    uvicorn.run(create_app(args.library, args.weights), host="127.0.0.1", port=args.port)
