import os
class Settings:
    DB_PATH=os.getenv("MOVIE_DB_PATH", "movie_graph_rag.db")
    MODEL_NAME=os.getenv("EMBEDDING_MODEL", "all-MiniLM-L6-v2")
    HOST=os.getenv("BACKEND_HOST", "127.0.0.1")
    PORT=int(os.getenv("BACKEND_PORT", "7860"))
