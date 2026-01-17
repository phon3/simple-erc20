// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {ERC20Burnable} from "@openzeppelin/contracts/token/ERC20/extensions/ERC20Burnable.sol";
import {ERC20Pausable} from "@openzeppelin/contracts/token/ERC20/extensions/ERC20Pausable.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {Ownable2Step} from "@openzeppelin/contracts/access/Ownable2Step.sol";

/**
 * @title SimpleToken
 * @author ph0n3
 * @notice A modern ERC20 token with mint, burn, and pause functionality
 * @dev Implements ERC20 with:
 *      - Burnable: Token holders can burn their own tokens
 *      - Pausable: Owner can pause all transfers in emergencies
 *      - Ownable2Step: Two-step ownership transfer for safety
 *      - Mintable: Owner can mint new tokens (no cap)
 */
contract SimpleToken is ERC20, ERC20Burnable, ERC20Pausable, Ownable2Step {
    /*//////////////////////////////////////////////////////////////
                            CUSTOM ERRORS
    //////////////////////////////////////////////////////////////*/

    /// @notice Thrown when trying to mint to the zero address
    error MintToZeroAddress();

    /// @notice Thrown when trying to mint zero tokens
    error MintAmountZero();

    /*//////////////////////////////////////////////////////////////
                                EVENTS
    //////////////////////////////////////////////////////////////*/

    /// @notice Emitted when tokens are minted
    /// @param to The recipient of the minted tokens
    /// @param amount The amount of tokens minted
    event TokensMinted(address indexed to, uint256 amount);

    /*//////////////////////////////////////////////////////////////
                              CONSTRUCTOR
    //////////////////////////////////////////////////////////////*/

    /**
     * @notice Creates the token with initial supply minted to deployer
     * @param name_ The name of the token (e.g., "Simple Token")
     * @param symbol_ The symbol of the token (e.g., "SMPL")
     * @param initialSupply_ The initial supply to mint (in wei, with 18 decimals)
     */
    constructor(
        string memory name_,
        string memory symbol_,
        uint256 initialSupply_
    ) ERC20(name_, symbol_) Ownable(msg.sender) {
        if (initialSupply_ > 0) {
            _mint(msg.sender, initialSupply_);
        }
    }

    /*//////////////////////////////////////////////////////////////
                            OWNER FUNCTIONS
    //////////////////////////////////////////////////////////////*/

    /**
     * @notice Mints new tokens to a specified address
     * @dev Only callable by the owner
     * @param to The address to receive the minted tokens
     * @param amount The amount of tokens to mint (in wei)
     */
    function mint(address to, uint256 amount) external onlyOwner {
        if (to == address(0)) revert MintToZeroAddress();
        if (amount == 0) revert MintAmountZero();

        _mint(to, amount);
        emit TokensMinted(to, amount);
    }

    /**
     * @notice Pauses all token transfers
     * @dev Only callable by the owner. Emits a Paused event.
     */
    function pause() external onlyOwner {
        _pause();
    }

    /**
     * @notice Unpauses all token transfers
     * @dev Only callable by the owner. Emits an Unpaused event.
     */
    function unpause() external onlyOwner {
        _unpause();
    }

    /*//////////////////////////////////////////////////////////////
                          INTERNAL OVERRIDES
    //////////////////////////////////////////////////////////////*/

    /**
     * @dev Hook that is called before any token transfer, including minting and burning.
     *      Ensures transfers are blocked when paused.
     */
    function _update(
        address from,
        address to,
        uint256 value
    ) internal override(ERC20, ERC20Pausable) {
        super._update(from, to, value);
    }
}
