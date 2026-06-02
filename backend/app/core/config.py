from typing import List, Literal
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

    # Gymbo Agent / LLM
    # Welcher Provider verwendet wird, hängt von LLM_PROVIDER ab.
    LLM_PROVIDER: Literal["anthropic", "openai", "gemini"] = "anthropic"

    ANTHROPIC_API_KEY: str = ""
    # Default: Haiku 4.5 — exzellent für Tool-Calling, ca. 5× günstiger als Sonnet.
    ANTHROPIC_MODEL: str = "claude-haiku-4-5-20251001"

    OPENAI_API_KEY: str = ""
    OPENAI_MODEL: str = "gpt-4o-mini"

    # Google Gemini hat einen großzügigen Free Tier (15 req/min, 1500 req/Tag bei Flash).
    # Key auf https://aistudio.google.com/apikey erstellen.
    GOOGLE_API_KEY: str = ""
    GEMINI_MODEL: str = "gemini-2.5-flash"

    model_config = SettingsConfigDict(env_file=".env", extra="ignore")


settings = Settings()
