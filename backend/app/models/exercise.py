from datetime import datetime
from typing import List, Optional

from pydantic import BaseModel, ConfigDict, Field

from app.models.common import MuscleGroup, utcnow


class ExerciseBase(BaseModel):
    name: str = Field(..., min_length=1, max_length=100)
    muscle_groups: List[MuscleGroup]
    sets: int = Field(..., ge=1, le=10)
    reps: int = Field(..., ge=1, le=100)
    rest_seconds: int = Field(default=90, ge=0, le=600)
    description: str = ""
    video_url: Optional[str] = None


class ExerciseCreate(ExerciseBase):
    pass


class ExerciseUpdate(BaseModel):
    name: Optional[str] = Field(None, min_length=1, max_length=100)
    muscle_groups: Optional[List[MuscleGroup]] = None
    sets: Optional[int] = Field(None, ge=1, le=10)
    reps: Optional[int] = Field(None, ge=1, le=100)
    rest_seconds: Optional[int] = Field(None, ge=0, le=600)
    description: Optional[str] = None
    video_url: Optional[str] = None


class ExerciseResponse(ExerciseBase):
    id: str
    created_at: datetime = Field(default_factory=utcnow)
    updated_at: datetime = Field(default_factory=utcnow)

    model_config = ConfigDict(populate_by_name=True)
