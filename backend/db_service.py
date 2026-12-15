import sqlite3, numpy as np
from config import Settings
ALLOWED_VECTOR_TABLES={'vibe','plot','quotes'}
def query_candidate_movies(search_params: dict, limit: int=2000):
    query="SELECT id,title,genres,overview,tagline,poster_path,vote_average,runtime,revenue,homepage FROM movies WHERE 1=1"; args=[]
    if not search_params.get('allow_adult',False): query += " AND (adult IS NULL OR lower(CAST(adult AS TEXT)) IN ('false','0','no'))"
    if search_params.get('max_runtime'): query += " AND runtime <= ? AND runtime > 0"; args.append(int(search_params['max_runtime']))
    if search_params.get('genre_filter'): query += " AND genres LIKE ?"; args.append('%'+str(search_params['genre_filter'])+'%')
    query += " LIMIT ?"; args.append(int(limit))
    with sqlite3.connect(Settings.DB_PATH) as conn: return conn.execute(query,args).fetchall()
def fetch_vectors_for_candidates(movie_ids, table_choice):
    if table_choice not in ALLOWED_VECTOR_TABLES or not movie_ids: return {}
    result={}
    with sqlite3.connect(Settings.DB_PATH) as conn:
        for start in range(0,len(movie_ids),800):
            batch=movie_ids[start:start+800]; marks=','.join('?' for _ in batch)
            try: rows=conn.execute(f'SELECT movie_id, vector FROM {table_choice}_vectors WHERE movie_id IN ({marks})',batch).fetchall()
            except sqlite3.OperationalError: return {}
            for mid,blob in rows:
                if blob: result[mid]=np.frombuffer(blob,dtype=np.float32).copy()
    return result
