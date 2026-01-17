// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script, console} from "forge-std/Script.sol";
import {SimpleToken} from "../src/SimpleToken.sol";

/**
 * @title DeploySimpleToken
 * @notice Deployment script for SimpleToken to local Anvil or any EVM chain
 * @dev Run with:
 *      anvil (in one terminal)
 *      forge script script/DeploySimpleToken.s.sol --rpc-url http://localhost:8545 --broadcast --private-key <PRIVATE_KEY>
 */
contract DeploySimpleToken is Script {
    // Token configuration
    string public constant TOKEN_NAME = "Simple Token";
    string public constant TOKEN_SYMBOL = "SMPL";
    uint256 public constant INITIAL_SUPPLY = 1_000_000 ether; // 1 million tokens (18 decimals)

    function run() external returns (SimpleToken) {
        // Get deployer private key from environment
        uint256 deployerPrivateKey = vm.envOr(
            "PRIVATE_KEY",
            uint256(
                0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80
            )
        ); // Default Anvil account 0

        vm.startBroadcast(deployerPrivateKey);

        SimpleToken token = new SimpleToken(
            TOKEN_NAME,
            TOKEN_SYMBOL,
            INITIAL_SUPPLY
        );

        vm.stopBroadcast();

        // Log deployment info
        console.log("=== SimpleToken Deployed ===");
        console.log("Address:", address(token));
        console.log("Name:", token.name());
        console.log("Symbol:", token.symbol());
        console.log("Total Supply:", token.totalSupply());
        console.log("Owner:", token.owner());
        console.log("============================");

        return token;
    }
}
