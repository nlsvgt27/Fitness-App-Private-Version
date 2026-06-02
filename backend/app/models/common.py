from datetime import datetime, timezone
from enum import Enum
from typing import Any

from bson import ObjectId
from pydantic import GetJsonSchemaHandler
from pydantic.json_schema import JsonSchemaValue
from pydantic_core import core_schema


class PyObjectId(str):
    """Pydantic v2 kompatibler ObjectId-Wrapper für MongoDB."""

    @classmethod
    def __get_pydantic_core_schema__(cls, _source_type: Any, _handler: Any) -> core_schema.CoreSchema:
        return core_schema.no_info_plain_validator_function(cls.validate)

    @classmethod
    def __get_pydantic_json_schema__(
        cls, _schema: core_schema.CoreSchema, handler: GetJsonSchemaHandler
    ) -> JsonSchemaValue:
        return handler(core_schema.str_schema())

    @classmethod
    def validate(cls, value: Any) -> str:
        if isinstance(value, ObjectId):
            return str(value)
        if isinstance(value, str) and ObjectId.is_valid(value):
            return value
        raise ValueError(f"Ungültige ObjectId: {value}")


class TrainingGoal(str, Enum):
    MUSCLE_GAIN = "muscle_gain"
    FAT_LOSS = "fat_loss"
    STRENGTH = "strength"
    ENDURANCE = "endurance"


class MuscleGroup(str, Enum):
    CHEST = "chest"
    BACK = "back"
    SHOULDERS = "shoulders"
    BICEPS = "biceps"
    TRICEPS = "triceps"
    LEGS = "legs"
    GLUTES = "glutes"
    CORE = "core"


def utcnow() -> datetime:
    """Aktueller Zeitpunkt als timezone-aware UTC-datetime.

    Wichtig: muss aware sein, sonst serialisiert Pydantic v2 das datetime ohne `Z`
    am Ende — und Swifts JSONDecoder mit `.iso8601` lehnt das ab.
    """
    return datetime.now(timezone.utc)


def serialize_doc(doc: dict) -> dict:
    """MongoDB-Dokument für Response normalisieren (_id → id)."""
    if doc is None:
        return doc
    if "_id" in doc:
        doc["id"] = str(doc.pop("_id"))
    return doc
