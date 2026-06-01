from typing import List

from fastapi import APIRouter, Depends, status

from app.api.deps import get_plan_service
from app.core.security import require_api_key
from app.models.plan import PlanCreate, PlanResponse, PlanUpdate
from app.services.plan_service import PlanService

router = APIRouter(prefix="/plans", tags=["plans"], dependencies=[Depends(require_api_key)])


@router.get("", response_model=List[PlanResponse])
async def list_plans(service: PlanService = Depends(get_plan_service)):
    return await service.list_plans()


@router.post("", response_model=PlanResponse, status_code=status.HTTP_201_CREATED)
async def create_plan(data: PlanCreate, service: PlanService = Depends(get_plan_service)):
    return await service.create_plan(data)


@router.get("/{plan_id}", response_model=PlanResponse)
async def get_plan(plan_id: str, service: PlanService = Depends(get_plan_service)):
    return await service.get_plan(plan_id)


@router.put("/{plan_id}", response_model=PlanResponse)
async def update_plan(
    plan_id: str, data: PlanUpdate, service: PlanService = Depends(get_plan_service)
):
    return await service.update_plan(plan_id, data)


@router.delete("/{plan_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_plan(plan_id: str, service: PlanService = Depends(get_plan_service)):
    await service.delete_plan(plan_id)
    return None
