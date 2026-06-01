from typing import List

from app.core.exceptions import NotFoundError
from app.models.common import utcnow
from app.models.plan import PlanCreate, PlanResponse, PlanUpdate
from app.repositories.plan_repository import PlanRepository


class PlanService:
    def __init__(self, repo: PlanRepository):
        self.repo = repo

    async def list_plans(self) -> List[PlanResponse]:
        docs = await self.repo.find_all(sort_field="created_at")
        return [PlanResponse(**d) for d in docs]

    async def get_plan(self, plan_id: str) -> PlanResponse:
        doc = await self.repo.find_by_id(plan_id)
        if not doc:
            raise NotFoundError("Plan", plan_id)
        return PlanResponse(**doc)

    async def create_plan(self, data: PlanCreate) -> PlanResponse:
        payload = data.model_dump()
        now = utcnow()
        payload["created_at"] = now
        payload["updated_at"] = now
        doc = await self.repo.create(payload)
        return PlanResponse(**doc)

    async def update_plan(self, plan_id: str, data: PlanUpdate) -> PlanResponse:
        payload = data.model_dump(exclude_none=True)
        payload["updated_at"] = utcnow()
        doc = await self.repo.update(plan_id, payload)
        if not doc:
            raise NotFoundError("Plan", plan_id)
        return PlanResponse(**doc)

    async def delete_plan(self, plan_id: str) -> None:
        deleted = await self.repo.delete(plan_id)
        if not deleted:
            raise NotFoundError("Plan", plan_id)
