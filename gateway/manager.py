import secrets
import hashlib
import time
import sqlite3
from config import GatewayConfig
from blockchain_service import BlockchainService

TIER_LIMIT_MAP = {
    0: ("FREE", 60),       
    1: ("PREMIUM", 300),   
    2: ("ENTERPRISE", 1200) 
}

blockchain_node = BlockchainService()

def generate_secure_api_key(wallet_address: str) -> str:
    raw_token = f"mesh_{secrets.token_urlsafe(32)}"
    hashed_token = hashlib.sha256(raw_token.encode()).hexdigest()
    with sqlite3.connect(GatewayConfig.GATEWAY_DB) as conn:
        cursor = conn.cursor()
        cursor.execute("INSERT OR IGNORE INTO api_users (wallet_address) VALUES (?)", (wallet_address,))
        cursor.execute("""
            INSERT INTO account_keys (api_key_hash, wallet_address, tokens_remaining, last_leak_timestamp)
            VALUES (?, ?, 60.0, ?)
        """, (hashed_token, wallet_address, time.time()))
        conn.commit()
    return raw_token

def validate_key_and_throttle(raw_key: str) -> tuple[bool, str]:
    hashed_token = hashlib.sha256(raw_key.encode()).hexdigest()
    current_time = time.time()
    with sqlite3.connect(GatewayConfig.GATEWAY_DB) as conn:
        cursor = conn.cursor()
        cursor.execute("SELECT wallet_address, tokens_remaining, last_leak_timestamp FROM account_keys WHERE api_key_hash = ?", (hashed_token,))
        row = cursor.fetchone()
        if not row: return False, "Invalid API Key signature provided."
        wallet, tokens, last_check = row
        on_chain_tier = blockchain_node.fetch_on_chain_user_tier(wallet)
        tier_name, max_limit = TIER_LIMIT_MAP.get(on_chain_tier, ("FREE", 60))
        refill_rate = max_limit / 60.0 
        elapsed = current_time - last_check
        refilled_tokens = min(float(max_limit), tokens + (elapsed * refill_rate))
        if refilled_tokens < 1.0:
            return False, f"Rate limit exceeded for tier: {tier_name}."
        new_token_balance = refilled_tokens - 1.0
        cursor.execute("UPDATE account_keys SET tokens_remaining = ?, last_leak_timestamp = ? WHERE api_key_hash = ?", (new_token_balance, current_time, hashed_token))
        cursor.execute("UPDATE api_users SET tier = ?, rate_limit_max = ? WHERE wallet_address = ?", (tier_name, max_limit, wallet))
        conn.commit()
        return True, wallet
