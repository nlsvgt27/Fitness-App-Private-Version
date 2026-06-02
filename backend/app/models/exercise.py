from datetime import datetime
from typing import List, Optional

from pydantic import BaseModel, ConfigDict, Field

from app.models.common import MuscleGroup, utcnow


class ExerciseBase(BaseModel):
    name: str = Field(..., min_length=1, max_length=100)
    sets: int = Field(..., ge=1, le=20)
    reps: int = Field(default=10, ge=1, le=200)
    rest_seconds: int = Field(default=90, ge=0, le=600)

    # Standardgewicht (Vorschlag); reale Gewichte werden pro Satz in TrainingDay geloggt.
    default_weight_kg: Optional[float] = Field(default=None, ge=0.0, le=1000.0)

    # Beschreibung + visuelle Hilfen
    description: str = ""
    image_url: Optional[str] = None
    video_url: Optional[str] = None

    # Equipment
    machine: Optional[str] = Field(default=None, max_length=100)
    aids: List[str] = Field(default_factory=list)  # z.B. ["Dumbbell", "Band", "Belt"]

    # Optional jetzt — User muss Muskelgruppe nicht zwingend pflegen
    muscle_groups: List[MuscleGroup] = Field(default_factory=list)


class ExerciseCreate(ExerciseBase):
    pass


class ExerciseUpdate(BaseModel):
    name: Optional[str] = Field(None, min_length=1, max_length=100)
    sets: Optional[int] = Field(None, ge=1, le=20)
    reps: Optional[int] = Field(None, ge=1, le=200)
    rest_seconds: Optional[int] = Field(None, ge=0, le=600)
    default_weight_kg: Optional[float] = Field(None, ge=0.0, le=1000.0)
    description: Optional[str] = None
    image_url: Optional[str] = None
    video_url: Optional[str] = None
    machine: Optional[str] = Field(None, max_length=100)
    aids: Optional[List[str]] = None
    muscle_groups: Optional[List[MuscleGroup]] = None


class ExerciseResponse(ExerciseBase):
    id: str
    created_at: datetime = Field(default_factory=utcnow)
    updated_at: datetime = Field(default_factory=utcnow)

    model_config = ConfigDict(populate_by_name=True)
