from datetime import datetime
from typing import List, Optional

from pydantic import BaseModel, ConfigDict, Field

from app.models.common import utcnow


class WorkoutBase(BaseModel):
    name: str = Field(..., min_length=1, max_length=100)
    description: str = ""
    exercise_ids: List[str] = Field(default_factory=list)


class WorkoutCreate(WorkoutBase):
    pass


class WorkoutUpdate(BaseModel):
    name: Optional[str] = Field(None, min_length=1, max_length=100)
    description: Optional[str] = None
    exercise_ids: Optional[List[str]] = None


class WorkoutResponse(WorkoutBase):
    id: str
    created_at: datetime = Field(default_factory=utcnow)
    updated_at: datetime = Field(default_factory=utcnow)

    model_config = ConfigDict(populate_by_name=True)
