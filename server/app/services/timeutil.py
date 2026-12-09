from datetime import date, datetime, time, timedelta
from zoneinfo import ZoneInfo, ZoneInfoNotFoundError

from app.services.errors import ServiceError


def get_tz(name: str | None) -> ZoneInfo:
    try:
        return ZoneInfo(name or "UTC")
    except (ZoneInfoNotFoundError, ValueError):
        raise ServiceError(f"Unknown timezone: {name}") from None


def parse_local(value: str, tz: ZoneInfo) -> datetime:
    """'YYYY-MM-DD' or ISO datetime. Naive values are read in tz."""
    try:
        if len(value) == 10:
            d = date.fromisoformat(value)
            return datetime.combine(d, time.min, tzinfo=tz)
        dt = datetime.fromisoformat(value)
    except ValueError:
        raise ServiceError(f"Invalid date/time: {value}") from None
    return dt if dt.tzinfo else dt.replace(tzinfo=tz)


def day_bounds_ms(day: str, tz: ZoneInfo) -> tuple[int, int]:
    start = parse_local(day, tz)
    end = datetime.combine(start.date() + timedelta(days=1), time.min, tzinfo=tz)
    return int(start.timestamp() * 1000), int(end.timestamp() * 1000)


def to_iso(ms: int, tz: ZoneInfo) -> str:
    return datetime.fromtimestamp(ms / 1000, tz).isoformat()
