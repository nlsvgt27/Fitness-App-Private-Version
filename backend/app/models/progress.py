from datetime import datetime
from typing import List, Optional

from pydantic import BaseModel, ConfigDict, Field

from app.models.common import utcnow


class SetLog(BaseModel):
    reps: int = Field(..., ge=0, le=200)
    weight_kg: float = Field(..., ge=0.0, le=1000.0)
    completed: bool = True


class ExerciseLog(BaseModel):
    exercise_id: str
    sets: List[SetLog] = Field(default_factory=list)


class ProgressBase(BaseModel):
    workout_id: str
    date: datetime = Field(default_factory=utcnow)
    duration_minutes: int = Field(..., ge=0, le=600)
    exercise_logs: List[ExerciseLog] = Field(default_factory=list)
    notes: str = ""


class ProgressCreate(ProgressBase):
    pass


class ProgressUpdate(BaseModel):
    duration_minutes: Optional[int] = Field(None, ge=0, le=600)
    exercise_logs: Optional[List[ExerciseLog]] = None
    notes: Optional[str] = None


class ProgressResponse(ProgressBase):
    id: str
    created_at: datetime = Field(default_factory=utcnow)

    model_config = ConfigDict(populate_by_name=True)


class ProgressStats(BaseModel):
    total_workouts: int
    total_duration_minutes: int
    total_volume_kg: float
    workouts_last_7_days: int
    workouts_last_30_days: int
