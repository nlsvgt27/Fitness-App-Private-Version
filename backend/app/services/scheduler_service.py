import logging

from apscheduler.schedulers.asyncio import AsyncIOScheduler
from apscheduler.triggers.cron import CronTrigger

logger = logging.getLogger(__name__)
_scheduler: AsyncIOScheduler | None = None


async def start_scheduler() -> None:
    global _scheduler
    if _scheduler is not None:
        return
    _scheduler = AsyncIOScheduler()
    _scheduler.add_job(
        send_daily_reminders,
        CronTrigger(hour=8, minute=0),
        id="daily_reminder",
        replace_existing=True,
    )
    _scheduler.start()
    logger.info("Scheduler gestartet (täglicher Reminder 08:00)")


async def stop_scheduler() -> None:
    global _scheduler
    if _scheduler is not None:
        _scheduler.shutdown(wait=False)
        _scheduler = None
        logger.info("Scheduler gestoppt")


async def send_daily_reminders() -> None:
    """Sendet tägliche Workout-Erinnerungen an alle registrierten Geräte."""
    from app.database import get_database
    from app.services.apns_service import apns_service

    db = await get_database()
    tokens = await db.device_tokens.find().to_list(length=None)
    for token_doc in tokens:
        await apns_service.send_notification(
            device_token=token_doc["device_token"],
            title="💪 Zeit für dein Training!",
            body="Dein heutiges Workout wartet auf dich.",
        )
