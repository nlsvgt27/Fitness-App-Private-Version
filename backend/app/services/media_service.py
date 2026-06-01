import shutil
import uuid
from pathlib import Path

from fastapi import UploadFile

from app.core.config import settings
from app.core.exceptions import NotFoundError, ValidationError


class MediaService:
    def __init__(self) -> None:
        self.upload_dir = Path(settings.UPLOAD_DIR)
        self.upload_dir.mkdir(parents=True, exist_ok=True)
        self.max_bytes = settings.MAX_VIDEO_SIZE_MB * 1024 * 1024

    async def save_video(self, file: UploadFile) -> dict:
        if not file.content_type or not file.content_type.startswith("video/"):
            raise ValidationError("Nur Video-Dateien sind erlaubt (content-type: video/*)")

        suffix = Path(file.filename or "video.mp4").suffix or ".mp4"
        filename = f"{uuid.uuid4()}{suffix}"
        filepath = self.upload_dir / filename

        size = 0
        with filepath.open("wb") as buffer:
            while chunk := await file.read(1024 * 1024):
                size += len(chunk)
                if size > self.max_bytes:
                    buffer.close()
                    filepath.unlink(missing_ok=True)
                    raise ValidationError(
                        f"Datei überschreitet Maximum von {settings.MAX_VIDEO_SIZE_MB} MB"
                    )
                buffer.write(chunk)

        return {
            "filename": filename,
            "url": f"/uploads/{filename}",
            "size_bytes": size,
        }

    def delete_video(self, filename: str) -> None:
        filepath = self.upload_dir / Path(filename).name
        if not filepath.exists():
            raise NotFoundError("Video", filename)
        filepath.unlink()


media_service = MediaService()
