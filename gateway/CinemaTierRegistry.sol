// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract CinemaTierRegistry {
    address public owner;
    
    // Maps standard user wallet public keys to their assigned streaming tiers
    // 0 = FREE (60 req/min), 1 = PREMIUM (300 req/min), 2 = ENTERPRISE (1200 req/min)
    mapping(address => uint8) public userTiers;

    event TierUpdated(address indexed user, uint8 indexed newTier);

    modifier onlyOwner() {
        require(msg.sender == owner, "Unauthorized: Not the contract deployer node.");
        _;
    }

    constructor() {
        owner = msg.sender;
    }

    function setTier(address _user, uint8 _tier) external onlyOwner {
        require(_tier <= 2, "Invalid Tier classification boundary configuration mapping.");
        userTiers[_user] = _tier;
        emit TierUpdated(_user, _tier);
    }

    function getUserTier(address _user) external view returns (uint8) {
        return userTiers[_user];
    }
}
