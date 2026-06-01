from datetime import datetime
from typing import Optional

from pydantic import BaseModel, ConfigDict, Field

from app.models.common import utcnow


class DeviceTokenRegister(BaseModel):
    device_token: str = Field(..., min_length=1)
    user_label: str = "default"


class DeviceTokenResponse(BaseModel):
    id: str
    device_token: str
    user_label: str
    created_at: datetime = Field(default_factory=utcnow)

    model_config = ConfigDict(populate_by_name=True)


class NotificationSchedule(BaseModel):
    title: str = Field(..., min_length=1, max_length=100)
    body: str = Field(..., min_length=1, max_length=500)
    scheduled_at: Optional[datetime] = None
    device_token: Optional[str] = None
