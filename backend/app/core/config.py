from typing import List
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    # App
    APP_NAME: str = "FitnessApp"
    DEBUG: bool = False
    API_KEY: str = "dev-key-change-me"

    # Database
    MONGODB_URL: str = "mongodb://localhost:27017"
    MONGODB_DB: str = "fitnessapp"

    # APNS (Apple Push)
    APNS_KEY_ID: str = ""
    APNS_TEAM_ID: str = ""
    APNS_BUNDLE_ID: str = "com.private.fitnessapp"
    APNS_KEY_PATH: str = "config/apns_key.p8"
    APNS_USE_SANDBOX: bool = True

    # Storage
    UPLOAD_DIR: str = "uploads"
    MAX_VIDEO_SIZE_MB: int = 500

    # CORS
    ALLOWED_ORIGINS: List[str] = ["http://localhost:3000", "http://localhost:8080"]

    model_config = SettingsConfigDict(env_file=".env", extra="ignore")


settings = Settings()
