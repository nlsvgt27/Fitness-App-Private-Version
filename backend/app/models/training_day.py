"""TrainingDay = ein konkreter Trainingstag im Wochenplaner.

Ein TrainingDay wird typischerweise aus einem Workout-Template gefüllt
(`source_workout_id`), kann danach aber pro Tag frei verändert werden, ohne
das Template zu beeinflussen.
"""
from datetime import datetime
from typing import List, Optional

from pydantic import BaseModel, ConfigDict, Field

from app.models.common import utcnow


class ScheduledSet(BaseModel):
    """Ein einzelner Satz an einem Trainingstag."""

    reps: int = Field(..., ge=0, le=200)
    weight_kg: float = Field(default=0.0, ge=0.0, le=1000.0)
    completed: bool = False


class ScheduledExercise(BaseModel):
    """Eine Übung an einem Trainingstag — mit konkret geplanten/durchgeführten Sätzen."""

    exercise_id: str
    # Snapshot, damit ein gelöschtes/umbenanntes Übungs-Template den Verlauf nicht zerstört
    name: str = ""
    sets: List[ScheduledSet] = Field(default_factory=list)
    notes: str = ""


class TrainingDayBase(BaseModel):
    date: datetime
    name: str = Field(default="", max_length=100)
    source_workout_id: Optional[str] = None
    exercises: List[ScheduledExercise] = Field(default_factory=list)
    notes: str = ""
    completed: bool = False


class TrainingDayCreate(TrainingDayBase):
    pass


class TrainingDayUpdate(BaseModel):
    name: Optional[str] = None
    exercises: Optional[List[ScheduledExercise]] = None
    notes: Optional[str] = None
    completed: Optional[bool] = None


class TrainingDayResponse(TrainingDayBase):
    id: str
    created_at: datetime = Field(default_factory=utcnow)
    updated_at: datetime = Field(default_factory=utcnow)

    model_config = ConfigDict(populate_by_name=True)
