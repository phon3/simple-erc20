// SPDX-License-Identifier: MIT
// Modernized from original MyToken.sol (Solidity 0.6.0) to 0.8.24
// Original: https://ropsten.etherscan.io/address/0x8df55a60a1c98281a60d6c89f59398bee854fbc8#code
pragma solidity ^0.8.24;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {ERC20Burnable} from "@openzeppelin/contracts/token/ERC20/extensions/ERC20Burnable.sol";
import {ERC20Capped} from "@openzeppelin/contracts/token/ERC20/extensions/ERC20Capped.sol";
import {AccessControl} from "@openzeppelin/contracts/access/AccessControl.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {Ownable2Step} from "@openzeppelin/contracts/access/Ownable2Step.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {IERC165} from "@openzeppelin/contracts/utils/introspection/IERC165.sol";

/*//////////////////////////////////////////////////////////////
                            CUSTOM ERRORS
//////////////////////////////////////////////////////////////*/

/// @notice Thrown when minting is finished
error MintingFinished();

/// @notice Thrown when transfers are disabled and caller is not an operator
error TransferNotEnabled();

/// @notice Thrown when minting after finish
error MintingAlreadyFinished();

/// @notice Thrown when non-minter tries to mint
error CallerNotMinter();

/// @notice Thrown when non-operator tries to transfer while disabled
error CallerNotOperator();

/*//////////////////////////////////////////////////////////////
                         ERC1363 INTERFACES
//////////////////////////////////////////////////////////////*/

/**
 * @title IERC1363Receiver
 * @dev Interface for contracts that want to support transferAndCall
 */
interface IERC1363Receiver {
    function onTransferReceived(
        address operator,
        address from,
        uint256 value,
        bytes calldata data
    ) external returns (bytes4);
}

/**
 * @title IERC1363Spender
 * @dev Interface for contracts that want to support approveAndCall
 */
interface IERC1363Spender {
    function onApprovalReceived(
        address owner,
        uint256 value,
        bytes calldata data
    ) external returns (bytes4);
}

/*//////////////////////////////////////////////////////////////
                           TOKEN RECOVER
//////////////////////////////////////////////////////////////*/

/**
 * @title TokenRecover
 * @dev Allows owner to recover any ERC20 token sent to this contract
 */
abstract contract TokenRecover is Ownable2Step {
    /**
     * @dev Recover ERC20 tokens sent to the contract
     * @param tokenAddress The token contract address
     * @param tokenAmount Number of tokens to recover
     */
    function recoverERC20(
        address tokenAddress,
        uint256 tokenAmount
    ) external onlyOwner {
        IERC20(tokenAddress).transfer(owner(), tokenAmount);
    }
}

/*//////////////////////////////////////////////////////////////
                              ROLES
//////////////////////////////////////////////////////////////*/

/**
 * @title Roles
 * @dev Role-based access control using OpenZeppelin AccessControl
 */
abstract contract Roles is AccessControl {
    bytes32 public constant MINTER_ROLE = keccak256("MINTER");
    bytes32 public constant OPERATOR_ROLE = keccak256("OPERATOR");

    modifier onlyMinter() {
        if (!hasRole(MINTER_ROLE, _msgSender())) revert CallerNotMinter();
        _;
    }

    modifier onlyOperator() {
        if (!hasRole(OPERATOR_ROLE, _msgSender())) revert CallerNotOperator();
        _;
    }
}

/*//////////////////////////////////////////////////////////////
                            BASE TOKEN
//////////////////////////////////////////////////////////////*/

/**
 * @title BaseToken
 * @author Original: vittominacori, Modernized: ph0n3
 * @notice A feature-rich ERC20 token with minting cap, burning, roles, and ERC1363 support
 * @dev Implements:
 *      - ERC20 with capped supply
 *      - ERC20Burnable for token burning
 *      - ERC1363 (transferAndCall, approveAndCall)
 *      - Role-based access (MINTER_ROLE, OPERATOR_ROLE)
 *      - Token recovery for accidentally sent tokens
 *      - Mint finishing (one-way toggle)
 *      - Transfer enable/disable
 */
contract BaseToken is ERC20Capped, ERC20Burnable, Roles, TokenRecover {
    /*//////////////////////////////////////////////////////////////
                                STATE
    //////////////////////////////////////////////////////////////*/

    /// @notice Whether minting is finished (one-way toggle)
    bool private _mintingFinished;

    /// @notice Whether transfers are enabled
    bool private _transferEnabled;

    /// @notice The number of decimals for the token
    uint8 private immutable _tokenDecimals;

    /*//////////////////////////////////////////////////////////////
                                EVENTS
    //////////////////////////////////////////////////////////////*/

    /// @dev Emitted when minting is finished
    event MintFinished();

    /// @dev Emitted when transfers are enabled
    event TransferEnabled();

    /*//////////////////////////////////////////////////////////////
                              MODIFIERS
    //////////////////////////////////////////////////////////////*/

    /// @dev Tokens can only be minted before minting is finished
    modifier canMint() {
        if (_mintingFinished) revert MintingFinished();
        _;
    }

    /// @dev Tokens can only be transferred if enabled or by an operator
    modifier canTransfer(address from) {
        if (!_transferEnabled && !hasRole(OPERATOR_ROLE, from)) {
            revert TransferNotEnabled();
        }
        _;
    }

    /*//////////////////////////////////////////////////////////////
                              CONSTRUCTOR
    //////////////////////////////////////////////////////////////*/

    /**
     * @param name_ Name of the token
     * @param symbol_ Symbol/ticker of the token
     * @param decimals_ Number of decimals (typically 18)
     * @param cap_ Maximum number of tokens mintable
     * @param initialSupply_ Initial token supply to mint to deployer
     * @param transferEnabled_ Whether transfers are enabled on creation
     * @param mintingFinished_ Whether minting is finished after creation
     */
    constructor(
        string memory name_,
        string memory symbol_,
        uint8 decimals_,
        uint256 cap_,
        uint256 initialSupply_,
        bool transferEnabled_,
        bool mintingFinished_
    ) ERC20(name_, symbol_) ERC20Capped(cap_) Ownable(msg.sender) {
        require(
            !mintingFinished_ || cap_ == initialSupply_,
            "BaseToken: if finish minting, cap must equal initialSupply"
        );

        _tokenDecimals = decimals_;

        // Setup roles
        _grantRole(DEFAULT_ADMIN_ROLE, msg.sender);
        _grantRole(MINTER_ROLE, msg.sender);
        _grantRole(OPERATOR_ROLE, msg.sender);

        if (initialSupply_ > 0) {
            _mint(msg.sender, initialSupply_);
        }

        if (mintingFinished_) {
            _mintingFinished = true;
            emit MintFinished();
        }

        if (transferEnabled_) {
            _transferEnabled = true;
            emit TransferEnabled();
        }
    }

    /*//////////////////////////////////////////////////////////////
                            VIEW FUNCTIONS
    //////////////////////////////////////////////////////////////*/

    /// @notice Returns the number of decimals
    function decimals() public view virtual override returns (uint8) {
        return _tokenDecimals;
    }

    /// @notice Returns whether minting is finished
    function mintingFinished() public view returns (bool) {
        return _mintingFinished;
    }

    /// @notice Returns whether transfers are enabled
    function transferEnabled() public view returns (bool) {
        return _transferEnabled;
    }

    /*//////////////////////////////////////////////////////////////
                           MINTING FUNCTIONS
    //////////////////////////////////////////////////////////////*/

    /**
     * @notice Mint new tokens
     * @param to Address to receive the tokens
     * @param value Amount of tokens to mint
     */
    function mint(address to, uint256 value) public canMint onlyMinter {
        _mint(to, value);
    }

    /**
     * @notice Permanently finish minting (one-way toggle)
     */
    function finishMinting() public canMint onlyOwner {
        _mintingFinished = true;
        emit MintFinished();
    }

    /*//////////////////////////////////////////////////////////////
                          TRANSFER CONTROL
    //////////////////////////////////////////////////////////////*/

    /**
     * @notice Enable transfers (one-way toggle for now, could be extended)
     */
    function enableTransfer() public onlyOwner {
        _transferEnabled = true;
        emit TransferEnabled();
    }

    /*//////////////////////////////////////////////////////////////
                           ERC20 OVERRIDES
    //////////////////////////////////////////////////////////////*/

    /// @dev Override transfer with canTransfer modifier
    function transfer(
        address to,
        uint256 value
    ) public virtual override canTransfer(_msgSender()) returns (bool) {
        return super.transfer(to, value);
    }

    /// @dev Override transferFrom with canTransfer modifier
    function transferFrom(
        address from,
        address to,
        uint256 value
    ) public virtual override canTransfer(from) returns (bool) {
        return super.transferFrom(from, to, value);
    }

    /// @dev Required override for ERC20Capped
    function _update(
        address from,
        address to,
        uint256 value
    ) internal virtual override(ERC20, ERC20Capped) {
        super._update(from, to, value);
    }

    /*//////////////////////////////////////////////////////////////
                         ERC1363 FUNCTIONS
    //////////////////////////////////////////////////////////////*/

    /**
     * @notice Transfer tokens and call onTransferReceived on the recipient
     * @param to Address to transfer to
     * @param value Amount to transfer
     * @return True if successful
     */
    function transferAndCall(address to, uint256 value) public returns (bool) {
        return transferAndCall(to, value, "");
    }

    /**
     * @notice Transfer tokens with data and call onTransferReceived
     * @param to Address to transfer to
     * @param value Amount to transfer
     * @param data Additional data to pass to receiver
     * @return True if successful
     */
    function transferAndCall(
        address to,
        uint256 value,
        bytes memory data
    ) public returns (bool) {
        transfer(to, value);
        require(
            _checkOnTransferReceived(msg.sender, to, value, data),
            "ERC1363: receiver rejected tokens"
        );
        return true;
    }

    /**
     * @notice Approve and call onApprovalReceived on the spender
     * @param spender Address to approve
     * @param value Amount to approve
     * @return True if successful
     */
    function approveAndCall(
        address spender,
        uint256 value
    ) public returns (bool) {
        return approveAndCall(spender, value, "");
    }

    /**
     * @notice Approve with data and call onApprovalReceived
     * @param spender Address to approve
     * @param value Amount to approve
     * @param data Additional data to pass to spender
     * @return True if successful
     */
    function approveAndCall(
        address spender,
        uint256 value,
        bytes memory data
    ) public returns (bool) {
        approve(spender, value);
        require(
            _checkOnApprovalReceived(spender, value, data),
            "ERC1363: spender rejected approval"
        );
        return true;
    }

    /*//////////////////////////////////////////////////////////////
                         ERC1363 INTERNAL
    //////////////////////////////////////////////////////////////*/

    function _checkOnTransferReceived(
        address from,
        address to,
        uint256 value,
        bytes memory data
    ) internal returns (bool) {
        if (to.code.length == 0) return true;

        try
            IERC1363Receiver(to).onTransferReceived(
                msg.sender,
                from,
                value,
                data
            )
        returns (bytes4 retval) {
            return retval == IERC1363Receiver.onTransferReceived.selector;
        } catch {
            return false;
        }
    }

    function _checkOnApprovalReceived(
        address spender,
        uint256 value,
        bytes memory data
    ) internal returns (bool) {
        if (spender.code.length == 0) return true;

        try
            IERC1363Spender(spender).onApprovalReceived(msg.sender, value, data)
        returns (bytes4 retval) {
            return retval == IERC1363Spender.onApprovalReceived.selector;
        } catch {
            return false;
        }
    }

    /*//////////////////////////////////////////////////////////////
                         ERC165 SUPPORT
    //////////////////////////////////////////////////////////////*/

    function supportsInterface(
        bytes4 interfaceId
    ) public view virtual override(AccessControl) returns (bool) {
        return super.supportsInterface(interfaceId);
    }
}
