import os, time, hashlib, sqlite3
from pathlib import Path
import httpx
from fastapi import FastAPI, HTTPException, Header
from pydantic import BaseModel, Field

app=FastAPI(title='CineMesh API Gateway',version='1.1.0')
DB=os.getenv('GATEWAY_DB','gateway_management.db'); CORE=os.getenv('VECTOR_CORE_URL','http://127.0.0.1:7860/api/recommendations'); DEV_KEY=os.getenv('CINEMESH_API_KEY','local-dev-key-change-me')
class ChatMessage(BaseModel): role:str; content:str
class OutboundPayload(BaseModel): history:list[ChatMessage]=Field(default_factory=list); user_query:str=Field(min_length=1,max_length=2000); top_n:int=Field(default=10,ge=1,le=30); gemini_api_key:str|None=None
def init_db():
 with sqlite3.connect(DB) as c: c.execute('CREATE TABLE IF NOT EXISTS api_users(api_key_hash TEXT PRIMARY KEY, created_at REAL NOT NULL, requests INTEGER NOT NULL DEFAULT 0)')
init_db()
def authorized(key): return key and (key==DEV_KEY or (lambda h: bool(sqlite3.connect(DB).execute('SELECT 1 FROM api_users WHERE api_key_hash=?',(h,)).fetchone()))(hashlib.sha256(key.encode()).hexdigest()))
@app.get('/health')
def health(): return {'status':'ok','service':'cinemesh-gateway','core_url':CORE}
@app.post('/api/gateway/register')
def register():
 # Demo registration creates a high-entropy gateway key. Wallet/blockchain registration is not enabled in local test mode.
 import secrets
 raw='mesh_'+secrets.token_urlsafe(32); digest=hashlib.sha256(raw.encode()).hexdigest()
 with sqlite3.connect(DB) as c: c.execute('INSERT INTO api_users(api_key_hash,created_at) VALUES(?,?)',(digest,time.time()))
 return {'status':'SUCCESS','mesh_api_key':raw,'mode':'local-demo'}
@app.post('/api/gateway/recommendations')
async def recommend(payload:OutboundPayload, x_cinemesh_api_key:str=Header(default='')):
 if not authorized(x_cinemesh_api_key): raise HTTPException(401,'Missing or invalid CineMesh API key. Set CINEMESH_API_KEY or register a demo key.')
 try:
  async with httpx.AsyncClient(timeout=90) as client: r=await client.post(CORE,json=payload.model_dump())
  if r.status_code>=400: raise HTTPException(r.status_code,r.text[:500])
  movies=r.json()
  return {'ai_response':f'I found {len(movies)} movie matches. Here are some recommendations based on your request.','movies':movies}
 except httpx.RequestError as e: raise HTTPException(503,f'Semantic backend unavailable: {e}')
