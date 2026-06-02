from fastapi import APIRouter

from app.api.v1.endpoints import (
    chat,
    exercises,
    media,
    notifications,
    plans,
    progress,
    training_days,
    workouts,
)

api_router = APIRouter()
api_router.include_router(plans.router)
api_router.include_router(workouts.router)
api_router.include_router(exercises.router)
api_router.include_router(progress.router)
api_router.include_router(training_days.router)
api_router.include_router(media.router)
api_router.include_router(notifications.router)
api_router.include_router(chat.router)
