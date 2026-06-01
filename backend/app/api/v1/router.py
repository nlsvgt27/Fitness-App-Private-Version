from fastapi import APIRouter

from app.api.v1.endpoints import exercises, media, notifications, plans, progress, workouts

api_router = APIRouter()
api_router.include_router(plans.router)
api_router.include_router(workouts.router)
api_router.include_router(exercises.router)
api_router.include_router(progress.router)
api_router.include_router(media.router)
api_router.include_router(notifications.router)
