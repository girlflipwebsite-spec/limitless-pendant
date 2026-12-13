from datetime import datetime

from sqlalchemy import DateTime, ForeignKey, String, UniqueConstraint
from sqlalchemy.orm import Mapped, mapped_column

from app.db.base import Base
from app.models._common import Timestamped, new_id


class Device(Timestamped, Base):
    __tablename__ = "devices"
    __table_args__ = (UniqueConstraint("user_id", "mac", name="uq_device_user_mac"),)

    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=new_id)
    user_id: Mapped[str] = mapped_column(ForeignKey("users.id", ondelete="CASCADE"), index=True)
    mac: Mapped[str] = mapped_column(String(64))
    name: Mapped[str] = mapped_column(String(120), default="Pendant")
    last_seen: Mapped[datetime | None] = mapped_column(DateTime(timezone=True), nullable=True)
