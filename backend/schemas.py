from typing import List, Optional
from pydantic import BaseModel, Field
class ChatMessage(BaseModel):
    role: str
    content: str
class RecommendationRequest(BaseModel):
    history: List[ChatMessage] = Field(default_factory=list)
    user_query: str = Field(min_length=1, max_length=2000)
    top_n: int = Field(default=10, ge=1, le=30)
    gemini_api_key: Optional[str] = None
class MovieResponse(BaseModel):
    id: int
    title: str
    genres: str
    overview: str
    tagline: str
    poster_path: str
    vote_average: float
    runtime: int
    revenue: int
    homepage: str
    similarity_score: float = 0.0
