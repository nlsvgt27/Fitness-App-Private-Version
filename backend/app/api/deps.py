from fastapi import Depends
from motor.motor_asyncio import AsyncIOMotorDatabase

from app.database import get_database
from app.repositories.exercise_repository import ExerciseRepository
from app.repositories.plan_repository import PlanRepository
from app.repositories.progress_repository import ProgressRepository
from app.repositories.workout_repository import WorkoutRepository
from app.services.exercise_service import ExerciseService
from app.services.plan_service import PlanService
from app.services.progress_service import ProgressService
from app.services.workout_service import WorkoutService


async def get_plan_service(db: AsyncIOMotorDatabase = Depends(get_database)) -> PlanService:
    return PlanService(PlanRepository(db.plans))


async def get_workout_service(db: AsyncIOMotorDatabase = Depends(get_database)) -> WorkoutService:
    return WorkoutService(WorkoutRepository(db.workouts))


async def get_exercise_service(db: AsyncIOMotorDatabase = Depends(get_database)) -> ExerciseService:
    return ExerciseService(ExerciseRepository(db.exercises))


async def get_progress_service(db: AsyncIOMotorDatabase = Depends(get_database)) -> ProgressService:
    return ProgressService(ProgressRepository(db.progress))
