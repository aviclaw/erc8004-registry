const { ethers } = require("hardhat");

async function main() {
    console.log("Deploying ERC8004Registry to Base Sepolia...");

    const [deployer] = await ethers.getSigners();
    console.log("Deploying with account:", deployer.address);

    const balance = await ethers.provider.getBalance(deployer.address);
    console.log("Account balance:", ethers.formatEther(balance), "ETH");

    const ERC8004Registry = await ethers.getContractFactory("ERC8004Registry");
    const registry = await ERC8004Registry.deploy();

    await registry.waitForDeployment();

    const address = await registry.getAddress();
    console.log("ERC8004Registry deployed to:", address);
    console.log("Transaction hash:", registry.deploymentTransaction().hash);

    console.log("\nRegister agent example:");
    console.log(`await registry.register("ipfs://...", ["audit", "solana"])`);

    console.log("\nVerify with:");
    console.log(`npx hardhat verify --network base-sepolia ${address}`);
}

main()
    .then(() => process.exit(0))
    .catch((error) => {
        console.error(error);
        process.exit(1);
    });
