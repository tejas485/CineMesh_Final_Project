import sqlite3
from config import GatewayConfig

def initialize_gateway_storage():
    with sqlite3.connect(GatewayConfig.GATEWAY_DB) as conn:
        cursor = conn.cursor()
        cursor.execute("""
            CREATE TABLE IF NOT EXISTS api_users (
                wallet_address TEXT PRIMARY KEY,
                registered_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                tier TEXT DEFAULT 'FREE',
                rate_limit_max INTEGER DEFAULT 60
            )
        """)
        cursor.execute("""
            CREATE TABLE IF NOT EXISTS account_keys (
                api_key_hash TEXT PRIMARY KEY,
                wallet_address TEXT,
                tokens_remaining REAL,
                last_leak_timestamp REAL,
                FOREIGN KEY(wallet_address) REFERENCES api_users(wallet_address)
            )
        """)
        conn.commit()

initialize_gateway_storage()
