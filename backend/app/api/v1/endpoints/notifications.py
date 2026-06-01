from fastapi import APIRouter, Depends, status
from motor.motor_asyncio import AsyncIOMotorDatabase

from app.core.security import require_api_key
from app.database import get_database
from app.models.common import serialize_doc, utcnow
from app.models.notification import (
    DeviceTokenRegister,
    DeviceTokenResponse,
    NotificationSchedule,
)
from app.services.apns_service import apns_service

router = APIRouter(
    prefix="/notifications", tags=["notifications"], dependencies=[Depends(require_api_key)]
)


@router.post(
    "/register",
    response_model=DeviceTokenResponse,
    status_code=status.HTTP_201_CREATED,
)
async def register_device(
    data: DeviceTokenRegister, db: AsyncIOMotorDatabase = Depends(get_database)
):
    # Upsert: gleicher Token überschreibt sich selbst
    now = utcnow()
    payload = data.model_dump()
    payload["created_at"] = now
    await db.device_tokens.update_one(
        {"device_token": data.device_token},
        {"$set": payload},
        upsert=True,
    )
    doc = await db.device_tokens.find_one({"device_token": data.device_token})
    return DeviceTokenResponse(**serialize_doc(doc))


@router.delete("/unregister", status_code=status.HTTP_204_NO_CONTENT)
async def unregister_device(
    device_token: str, db: AsyncIOMotorDatabase = Depends(get_database)
):
    await db.device_tokens.delete_one({"device_token": device_token})
    return None


@router.post("/schedule", status_code=status.HTTP_202_ACCEPTED)
async def schedule_notification(
    data: NotificationSchedule, db: AsyncIOMotorDatabase = Depends(get_database)
):
    # Sofort senden (scheduled_at wird in Phase 4 mit APScheduler implementiert)
    if data.device_token:
        sent = await apns_service.send_notification(
            device_token=data.device_token, title=data.title, body=data.body
        )
        return {"sent": sent, "device_token": data.device_token[:8] + "…"}

    tokens = await db.device_tokens.find().to_list(length=None)
    results = []
    for t in tokens:
        sent = await apns_service.send_notification(
            device_token=t["device_token"], title=data.title, body=data.body
        )
        results.append({"device_token": t["device_token"][:8] + "…", "sent": sent})
    return {"results": results}
