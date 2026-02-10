const { ethers } = require("hardhat");

async function main() {
    const CONTRACT_ADDRESS = "0x7724b4990eaB60398b9e7f327582Ab09Df76538B";
    
    const [deployer] = await ethers.getSigners();
    console.log("Registering agent with:", deployer.address);
    
    const registry = await ethers.getContractAt("ERC8004Registry", CONTRACT_ADDRESS);
    
    const metadataURI = "https://raw.githubusercontent.com/aviclaw/avi-metadata/main/agent.json";
    const capabilities = ["coding", "security", "automation", "solidity", "solana"];
    
    console.log("Registering agent...");
    const tx = await registry.register(metadataURI, capabilities);
    console.log("Transaction:", tx.hash);
    
    const receipt = await tx.wait();
    console.log("Confirmed in block:", receipt.blockNumber);
    
    const agentId = await registry.nextAgentId() - 1n;
    console.log("Registered as Agent ID:", agentId.toString());
    
    const agent = await registry.getAgent(agentId);
    console.log("Agent details:", {
        owner: agent.owner,
        metadataURI: agent.metadataURI,
        capabilities: agent.capabilities,
        registeredAt: new Date(Number(agent.registeredAt) * 1000).toISOString()
    });
}

main()
    .then(() => process.exit(0))
    .catch((error) => {
        console.error(error);
        process.exit(1);
    });
