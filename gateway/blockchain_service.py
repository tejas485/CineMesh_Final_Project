from web3 import Web3
from config import GatewayConfig

class BlockchainService:
    def __init__(self):
        self.w3 = Web3(Web3.HTTPProvider(GatewayConfig.RPC_PROVIDER_URL))
        self.contract = self.w3.eth.contract(
            address=self.w3.to_checksum_address(GatewayConfig.CONTRACT_ADDRESS),
            abi=GatewayConfig.CONTRACT_ABI
        )

    def fetch_on_chain_user_tier(self, wallet_address: str) -> int:
        try:
            checksum_address = self.w3.to_checksum_address(wallet_address)
            tier_code = self.contract.functions.getUserTier(checksum_address).call()
            return int(tier_code)
        except Exception:
            return 0
