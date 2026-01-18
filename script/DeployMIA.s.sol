// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script, console} from "forge-std/Script.sol";
import {BaseToken} from "../src/MyToken.sol";

/**
 * @title DeployMIA
 * @notice Script to deploy the MIA Mianta token to any network
 */
contract DeployMIA is Script {
    function run() external {
        // --- Deployment Parameters ---
        string memory name = "MIA Mianta";
        string memory symbol = "MIA";
        uint8 decimals = 18;
        uint256 supplyAmount = 1_000_000_000 * 10 ** 18; // 1 Billion MIA
        uint256 cap = supplyAmount; // Fixed supply
        bool transferEnabled = true;
        bool mintingFinished = true;

        // Retrieve private key from environment or use Anvil default
        uint256 deployerPrivateKey = vm.envOr(
            "PRIVATE_KEY",
            uint256(
                0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80
            )
        );

        vm.startBroadcast(deployerPrivateKey);

        BaseToken mia = new BaseToken(
            name,
            symbol,
            decimals,
            cap,
            supplyAmount,
            transferEnabled,
            mintingFinished
        );

        vm.stopBroadcast();

        console.log("MIA Mianta deployed at:", address(mia));
        console.log("Total Supply:", mia.totalSupply() / 10 ** 18, "MIA");
        console.log("Owner:", mia.owner());
    }
}
