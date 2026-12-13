"""Fixed-window rate limit: 180 requests per minute per API key or user.
Redis-backed in production (shared between workers), in-memory otherwise."""

import time
from dataclasses import dataclass

from app.core.config import get_settings

WINDOW_SECONDS = 60


@dataclass
class RateResult:
    allowed: bool
    retry_after: int = 0


class MemoryLimiter:
    def __init__(self) -> None:
        self._hits: dict[str, tuple[int, int]] = {}

    def hit(self, subject: str, limit: int) -> RateResult:
        now = int(time.time())
        window = now // WINDOW_SECONDS
        win, count = self._hits.get(subject, (window, 0))
        if win != window:
            win, count = window, 0
        count += 1
        self._hits[subject] = (win, count)
        if count > limit:
            return RateResult(False, (win + 1) * WINDOW_SECONDS - now)
        return RateResult(True)


class RedisLimiter:
    def __init__(self, client) -> None:
        self.client = client

    def hit(self, subject: str, limit: int) -> RateResult:
        now = int(time.time())
        window = now // WINDOW_SECONDS
        key = f"rl:{subject}:{window}"
        count = self.client.incr(key)
        if count == 1:
            self.client.expire(key, WINDOW_SECONDS + 5)
        if count > limit:
            return RateResult(False, (window + 1) * WINDOW_SECONDS - now)
        return RateResult(True)


_limiter: MemoryLimiter | RedisLimiter | None = None


def get_limiter():
    global _limiter
    if _limiter is None:
        s = get_settings()
        if s.queue_mode == "redis":
            import redis

            _limiter = RedisLimiter(redis.Redis.from_url(s.redis_url))
        else:
            _limiter = MemoryLimiter()
    return _limiter


def set_limiter(limiter) -> None:
    global _limiter
    _limiter = limiter
