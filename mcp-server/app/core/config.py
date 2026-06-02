from pydantic_settings import BaseSettings, SettingsConfigDict


class MCPSettings(BaseSettings):
    BACKEND_URL: str = "http://localhost:8000"
    BACKEND_API_KEY: str = "dev-key-change-me"
    REQUEST_TIMEOUT: float = 30.0

    model_config = SettingsConfigDict(env_file=".env", extra="ignore")


mcp_settings = MCPSettings()
