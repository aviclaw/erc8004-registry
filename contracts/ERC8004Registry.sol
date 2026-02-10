// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import {ERC721Enumerable} from "@openzeppelin/contracts/token/ERC721/extensions/ERC721Enumerable.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

contract ERC8004Registry is ERC721, ERC721Enumerable, Ownable, ReentrancyGuard {

    struct Agent {
        address owner;
        string metadataURI;
        string[] capabilities;
        uint256 registeredAt;
        uint256 totalRatingSum;
        uint256 totalRatings;
    }

    mapping(uint256 => Agent) public agents;
    mapping(string => uint256[]) public capabilityIndex;
    mapping(uint256 => mapping(address => bool)) public hasRated;
    uint256 public nextAgentId;
    uint8 public constant MAX_RATING = 5;
    uint8 public constant MIN_RATING = 1;

    event AgentRegistered(uint256 indexed agentId, address indexed owner, string metadataURI, uint256 registeredAt);
    event AgentUpdated(uint256 indexed agentId, string newMetadataURI, uint256 updatedAt);
    event AgentRated(uint256 indexed agentId, address indexed rater, uint8 rating, uint256 newAvgRating);
    event CapabilityAdded(uint256 indexed agentId, string capability);

    constructor() ERC721("ERC8004 Agent Registry", "AGENT") Ownable(msg.sender) {
        nextAgentId = 1;
    }

    function register(string memory metadataURI, string[] memory capabilities) external nonReentrant returns (uint256 agentId) {
        require(bytes(metadataURI).length > 0, "Metadata URI cannot be empty");
        require(capabilities.length > 0, "At least one capability required");

        agentId = nextAgentId;
        nextAgentId++;

        Agent storage newAgent = agents[agentId];
        newAgent.owner = msg.sender;
        newAgent.metadataURI = metadataURI;
        newAgent.registeredAt = block.timestamp;

        for (uint256 i = 0; i < capabilities.length; i++) {
            string memory capability = capabilities[i];
            require(bytes(capability).length > 0, "Capability cannot be empty");
            newAgent.capabilities.push(capability);
            capabilityIndex[capability].push(agentId);
            emit CapabilityAdded(agentId, capability);
        }

        _safeMint(msg.sender, agentId);
        emit AgentRegistered(agentId, msg.sender, metadataURI, block.timestamp);

        return agentId;
    }

    function updateAgent(uint256 agentId, string memory newMetadataURI) external {
        require(_exists(agentId), "Agent does not exist");
        require(bytes(newMetadataURI).length > 0, "Metadata URI cannot be empty");
        require(ownerOf(agentId) == msg.sender, "Only owner can update");

        agents[agentId].metadataURI = newMetadataURI;
        emit AgentUpdated(agentId, newMetadataURI, block.timestamp);
    }

    function rateAgent(uint256 agentId, uint8 rating) external {
        require(_ownerOf(agentId) != address(0), "Agent does not exist");
        require(rating >= MIN_RATING && rating <= MAX_RATING, "Rating must be 1-5");
        require(ownerOf(agentId) != msg.sender, "Cannot rate own agent");
        require(!hasRated[agentId][msg.sender], "Already rated");

        Agent storage agent = agents[agentId];
        agent.totalRatingSum += rating;
        agent.totalRatings++;
        hasRated[agentId][msg.sender] = true;

        uint256 avgRating = agent.totalRatingSum / agent.totalRatings;
        emit AgentRated(agentId, msg.sender, rating, avgRating);
    }

    function getAgent(uint256 agentId) external view returns (Agent memory) {
        require(_ownerOf(agentId) != address(0), "Agent does not exist");
        return agents[agentId];
    }

    function getAgentsByCapability(string memory capability) external view returns (uint256[] memory) {
        return capabilityIndex[capability];
    }

    function getAgentRating(uint256 agentId) external view returns (uint256 avgRating, uint256 totalRatings) {
        require(_ownerOf(agentId) != address(0), "Agent does not exist");
        Agent memory agent = agents[agentId];
        totalRatings = agent.totalRatings;
        if (totalRatings == 0) {
            avgRating = 0;
        } else {
            avgRating = (agent.totalRatingSum * 100) / totalRatings;
        }
        return (avgRating, totalRatings);
    }

    function getAgentsByOwner(address owner) external view returns (uint256[] memory) {
        uint256 tokenCount = balanceOf(owner);
        uint256[] memory tokenIds = new uint256[](tokenCount);
        for (uint256 i = 0; i < tokenCount; i++) {
            tokenIds[i] = tokenOfOwnerByIndex(owner, i);
        }
        return tokenIds;
    }

    function getTotalAgents() external view returns (uint256) {
        return nextAgentId - 1;
    }

    function _exists(uint256 tokenId) internal view returns (bool) {
        return _ownerOf(tokenId) != address(0);
    }

    function supportsInterface(bytes4 interfaceId) public view virtual override(ERC721, ERC721Enumerable) returns (bool) {
        return super.supportsInterface(interfaceId);
    }

    function _update(address to, uint256 tokenId, address auth) internal virtual override(ERC721, ERC721Enumerable) returns (address) {
        return super._update(to, tokenId, auth);
    }

    function _increaseBalance(address account, uint128 value) internal virtual override(ERC721, ERC721Enumerable) {
        super._increaseBalance(account, value);
    }
}
