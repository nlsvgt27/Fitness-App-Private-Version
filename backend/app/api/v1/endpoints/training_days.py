from datetime import datetime
from typing import List, Optional

from fastapi import APIRouter, Depends, Query, status
from motor.motor_asyncio import AsyncIOMotorDatabase

from app.core.security import require_api_key
from app.database import get_database
from app.models.training_day import (
    TrainingDayCreate,
    TrainingDayResponse,
    TrainingDayUpdate,
)
from app.repositories.exercise_repository import ExerciseRepository
from app.repositories.training_day_repository import TrainingDayRepository
from app.repositories.workout_repository import WorkoutRepository
from app.services.training_day_service import TrainingDayService

router = APIRouter(
    prefix="/training-days", tags=["training-days"], dependencies=[Depends(require_api_key)]
)


async def get_service(db: AsyncIOMotorDatabase = Depends(get_database)) -> TrainingDayService:
    return TrainingDayService(
        TrainingDayRepository(db.training_days),
        WorkoutRepository(db.workouts),
        ExerciseRepository(db.exercises),
    )


@router.get("", response_model=List[TrainingDayResponse])
async def list_training_days(
    week_start: Optional[datetime] = Query(default=None, description="Beliebiges Datum innerhalb der Woche (Mo–So)"),
    start: Optional[datetime] = Query(default=None),
    end: Optional[datetime] = Query(default=None),
    service: TrainingDayService = Depends(get_service),
):
    if start and end:
        return await service.list_in_range(start, end)
    return await service.list_week(week_start)


@router.post("", response_model=TrainingDayResponse, status_code=status.HTTP_201_CREATED)
async def create_training_day(
    data: TrainingDayCreate, service: TrainingDayService = Depends(get_service)
):
    return await service.create(data)


@router.post(
    "/from-workout",
    response_model=TrainingDayResponse,
    status_code=status.HTTP_201_CREATED,
)
async def create_from_workout(
    workout_id: str,
    date: datetime,
    service: TrainingDayService = Depends(get_service),
):
    return await service.create_from_workout(workout_id, date)


@router.get("/{day_id}", response_model=TrainingDayResponse)
async def get_training_day(day_id: str, service: TrainingDayService = Depends(get_service)):
    return await service.get(day_id)


@router.put("/{day_id}", response_model=TrainingDayResponse)
async def update_training_day(
    day_id: str, data: TrainingDayUpdate, service: TrainingDayService = Depends(get_service)
):
    return await service.update(day_id, data)


@router.delete("/{day_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_training_day(
    day_id: str, service: TrainingDayService = Depends(get_service)
):
    await service.delete(day_id)
    return None
