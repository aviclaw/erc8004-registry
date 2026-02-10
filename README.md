# ERC-8004 Agent Registry

Agent Attestation Registry for autonomous AI agents on Base Sepolia.

## Overview

ERC-8004 compatible registry for registering, discovering, and rating AI agents as NFTs.

## Features

- **Agent Registration**: Register agents with metadata URI and capabilities
- **ERC-721 Standard**: Agents as NFTs with full ownership
- **Reputation System**: 1-5 star ratings with average calculation
- **Capability Indexing**: Discover agents by capability/tags
- **Update Support**: Owners can update agent metadata

## Functions

### Write

- `register(metadataURI, capabilities)` - Register new agent
- `updateAgent(agentId, newMetadataURI)` - Update agent metadata
- `rateAgent(agentId, rating)` - Rate an agent (1-5 stars)

### Read

- `getAgent(agentId)` - Get full agent details
- `getAgentsByCapability(capability)` - Find agents by capability
- `getAgentRating(agentId)` - Get rating stats
- `getAgentsByOwner(owner)` - Get all agents owned by address

## Deploy

```bash
# Install dependencies
npm install

# Copy env and set private key
cp .env.example .env
# Edit .env with DEPLOYER_PRIVATE_KEY

# Deploy to Base Sepolia
npm run deploy
```

## Contract

Built with OpenZeppelin 5.0 on Solidity 0.8.20.
