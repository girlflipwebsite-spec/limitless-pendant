from pydantic import BaseModel, Field


class PageKeyIn(BaseModel):
    session: int
    run: int
    seq: int


class CheckRequest(BaseModel):
    device_mac: str = Field(min_length=1, max_length=64)
    pages: list[PageKeyIn] = Field(max_length=20000)


class CheckResponse(BaseModel):
    unknown: list[PageKeyIn]


class IngestMetadata(BaseModel):
    device_mac: str = Field(min_length=1, max_length=64)
    device_name: str | None = Field(default=None, max_length=120)
    session: int
    run: int
    page_seqs: list[int] = Field(min_length=1, max_length=20000)
    first_absolute_timestamp_ms: int = Field(gt=0)
    chunk_offsets: list[dict] = Field(default_factory=list)


class IngestResponse(BaseModel):
    recording_id: str | None
    status: str  # queued | duplicate
    duplicate: bool
