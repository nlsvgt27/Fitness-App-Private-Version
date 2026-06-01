from datetime import datetime
from typing import List, Optional

from pydantic import BaseModel, ConfigDict, Field

from app.models.common import TrainingGoal, utcnow


class PlanBase(BaseModel):
    name: str = Field(..., min_length=1, max_length=100)
    goal: TrainingGoal
    days_per_week: int = Field(..., ge=1, le=7)


class PlanCreate(PlanBase):
    workout_ids: List[str] = Field(default_factory=list)


class PlanUpdate(BaseModel):
    name: Optional[str] = Field(None, min_length=1, max_length=100)
    goal: Optional[TrainingGoal] = None
    days_per_week: Optional[int] = Field(None, ge=1, le=7)
    workout_ids: Optional[List[str]] = None


class PlanResponse(PlanBase):
    id: str
    workout_ids: List[str] = Field(default_factory=list)
    created_at: datetime = Field(default_factory=utcnow)
    updated_at: datetime = Field(default_factory=utcnow)

    model_config = ConfigDict(populate_by_name=True)
