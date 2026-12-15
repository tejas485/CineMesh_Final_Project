import os, json, sqlite3, re
from pathlib import Path
from typing import List
import numpy as np
from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from schemas import RecommendationRequest, MovieResponse
from ai_agent import decompose_user_intent
from db_service import query_candidate_movies, fetch_vectors_for_candidates
from vector_math import calculate_cosine_similarity
from config import Settings

app = FastAPI(title="CineMesh Semantic Movie API", version="2.1.0")
app.add_middleware(CORSMiddleware, allow_origin_regex=r"https?://(localhost|127\.0\.0\.1)(:\d+)?", allow_credentials=False, allow_methods=["GET","POST","OPTIONS"], allow_headers=["*"])
_model = None

def embed(text):
    global _model
    try:
        from sentence_transformers import SentenceTransformer
        if _model is None: _model = SentenceTransformer(Settings.MODEL_NAME)
        return np.asarray(_model.encode(text), dtype=np.float32)
    except Exception as exc:
        print(f"Embedding model unavailable; using metadata rank fallback: {exc}")
        return None

def intent(history, query, api_key):
    if api_key:
        try: return decompose_user_intent(history, query, api_key)
        except Exception as exc: print(f"Gemini intent fallback: {exc}")
    q=query.lower()
    idx='plot' if any(w in q for w in ['story','plot','twist','journey','narrative']) else 'vibe'
    return {'vector_target':query,'vector_index_choice':idx,'genre_filter':None,'max_runtime':None,'allow_adult':False}

@app.get('/health')
def health():
    db_path=Path(Settings.DB_PATH)
    count=0
    if db_path.exists():
        try:
            with sqlite3.connect(db_path) as conn: count=conn.execute('SELECT COUNT(*) FROM movies').fetchone()[0]
        except sqlite3.Error: pass
    return {'status':'ok','service':'cinemesh-semantic-backend','database_exists':db_path.exists(),'movie_count':count}

@app.get('/api/movies')
def list_demo_movies(limit: int = 100):
    limit=max(1,min(int(limit),100))
    if not Path(Settings.DB_PATH).exists(): raise HTTPException(503,'Movie database missing. Run python seed_demo_db.py.')
    with sqlite3.connect(Settings.DB_PATH) as conn:
        conn.row_factory=sqlite3.Row
        rows=conn.execute('SELECT id,title,genres,overview,vote_average,runtime FROM movies ORDER BY id LIMIT ?', (limit,)).fetchall()
    return [dict(row) for row in rows]

@app.post('/api/recommendations', response_model=List[MovieResponse])
async def recommendations(request: RecommendationRequest):
    if not Path(Settings.DB_PATH).exists(): raise HTTPException(503, 'Movie database missing. Run python seed_demo_db.py or point MOVIE_DB_PATH to your dataset.')
    history='\n'.join(f'{m.role}: {m.content}' for m in request.history[-12:])
    params=intent(history, request.user_query, request.gemini_api_key or os.getenv('GEMINI_API_KEY',''))
    candidates=query_candidate_movies(params, limit=max(100, request.top_n*20))
    if not candidates: return []
    ids=[row[0] for row in candidates]
    table=params.get('vector_index_choice','vibe')
    vector_map=fetch_vectors_for_candidates(ids, table)
    qvec=embed(params.get('vector_target') or request.user_query) if vector_map else None
    ranked=[]
    for row in candidates:
        mid=row[0]; score=0.0
        vec=vector_map.get(mid)
        if qvec is not None and vec is not None and vec.ndim==1 and vec.shape==qvec.shape:
            score=float(calculate_cosine_similarity(qvec, vec.reshape(1,-1))[0])
        else:
            hay=' '.join(str(x or '') for x in [row[1],row[2],row[3],row[4]]).lower()
            terms=set(re.findall(r'[a-z0-9]+',request.user_query.lower()))
            score=sum(1 for t in terms if len(t)>2 and t in hay)/max(len(terms),1)
        ranked.append((score,row))
    ranked.sort(key=lambda item:item[0], reverse=True)
    out=[]
    for score,row in ranked[:request.top_n]:
        # DB row columns: id,title,genres,overview,tagline,poster_path,vote_average,runtime,revenue,homepage
        out.append(MovieResponse(id=int(row[0]),title=str(row[1] or 'Unknown'),genres=str(row[2] or ''),overview=str(row[3] or ''),tagline=str(row[4] or ''),poster_path=str(row[5] or ''),vote_average=float(row[6] or 0),runtime=int(row[7] or 0),revenue=int(row[8] or 0),homepage=str(row[9] or ''),similarity_score=float(score)))
    return out
