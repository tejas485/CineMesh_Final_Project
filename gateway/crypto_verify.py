from eth_account.messages import encode_defunct
from eth_account import Account
from config import GatewayConfig

def verify_ethereum_signature(wallet_address: str, signature: str, timestamp: str) -> bool:
    try:
        full_message = f"{GatewayConfig.AUTH_CHALLENGE}{timestamp}"
        encoded_msg = encode_defunct(text=full_message)
        recovered_address = Account.recover_message(encoded_msg, signature=signature)
        return recovered_address.lower() == wallet_address.lower()
    except Exception:
        return False
