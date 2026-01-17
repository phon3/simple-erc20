// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test, console} from "forge-std/Test.sol";
import {BaseToken, MintingFinished, TransferNotEnabled, CallerNotMinter} from "../src/MyToken.sol";

/**
 * @title BaseToken Test Suite
 * @notice Comprehensive tests for the modernized MyToken/BaseToken contract
 */
contract BaseTokenTest is Test {
    BaseToken public token;

    address public owner;
    address public alice;
    address public bob;
    address public minter;
    address public operator;

    // Token parameters
    string public constant TOKEN_NAME = "My Token";
    string public constant TOKEN_SYMBOL = "MTK";
    uint8 public constant TOKEN_DECIMALS = 18;
    uint256 public constant TOKEN_CAP = 10_000_000 ether; // 10M cap
    uint256 public constant INITIAL_SUPPLY = 1_000_000 ether; // 1M initial

    /*//////////////////////////////////////////////////////////////
                                SETUP
    //////////////////////////////////////////////////////////////*/

    function setUp() public {
        owner = address(this);
        alice = makeAddr("alice");
        bob = makeAddr("bob");
        minter = makeAddr("minter");
        operator = makeAddr("operator");

        // Deploy with transfers enabled
        token = new BaseToken(
            TOKEN_NAME,
            TOKEN_SYMBOL,
            TOKEN_DECIMALS,
            TOKEN_CAP,
            INITIAL_SUPPLY,
            true, // transferEnabled
            false // mintingFinished
        );

        // Grant roles
        token.grantRole(token.MINTER_ROLE(), minter);
        token.grantRole(token.OPERATOR_ROLE(), operator);
    }

    /*//////////////////////////////////////////////////////////////
                          DEPLOYMENT TESTS
    //////////////////////////////////////////////////////////////*/

    function test_DeploymentSetsCorrectName() public view {
        assertEq(token.name(), TOKEN_NAME);
    }

    function test_DeploymentSetsCorrectSymbol() public view {
        assertEq(token.symbol(), TOKEN_SYMBOL);
    }

    function test_DeploymentSetsCorrectDecimals() public view {
        assertEq(token.decimals(), TOKEN_DECIMALS);
    }

    function test_DeploymentSetsCap() public view {
        assertEq(token.cap(), TOKEN_CAP);
    }

    function test_DeploymentMintsInitialSupply() public view {
        assertEq(token.balanceOf(owner), INITIAL_SUPPLY);
        assertEq(token.totalSupply(), INITIAL_SUPPLY);
    }

    function test_DeploymentSetsOwner() public view {
        assertEq(token.owner(), owner);
    }

    function test_DeploymentTransfersEnabled() public view {
        assertTrue(token.transferEnabled());
    }

    function test_DeploymentMintingNotFinished() public view {
        assertFalse(token.mintingFinished());
    }

    function test_DeploymentWithMintingFinished() public {
        // Cap must equal initialSupply when mintingFinished
        BaseToken finishedToken = new BaseToken(
            "Finished",
            "FIN",
            18,
            INITIAL_SUPPLY,
            INITIAL_SUPPLY, // cap == initialSupply
            true,
            true // transferEnabled, mintingFinished
        );
        assertTrue(finishedToken.mintingFinished());
    }

    /*//////////////////////////////////////////////////////////////
                           TRANSFER TESTS
    //////////////////////////////////////////////////////////////*/

    function test_TransferTokens() public {
        uint256 amount = 100 ether;
        token.transfer(alice, amount);
        assertEq(token.balanceOf(alice), amount);
    }

    function test_TransferFromWithApproval() public {
        uint256 amount = 100 ether;
        token.transfer(alice, amount);

        vm.prank(alice);
        token.approve(bob, amount);

        vm.prank(bob);
        token.transferFrom(alice, bob, amount);

        assertEq(token.balanceOf(bob), amount);
    }

    function test_TransferDisabledForNonOperator() public {
        // Deploy new token with transfers disabled
        BaseToken disabledToken = new BaseToken(
            "Disabled",
            "DIS",
            18,
            TOKEN_CAP,
            INITIAL_SUPPLY,
            false, // transferEnabled = false
            false
        );

        // Transfer some tokens to alice (owner is operator, so this works)
        disabledToken.transfer(alice, 200 ether);

        // Alice (non-operator) tries to transfer - should fail
        vm.prank(alice);
        vm.expectRevert(TransferNotEnabled.selector);
        disabledToken.transfer(bob, 100 ether);
    }

    function test_OperatorCanTransferWhenDisabled() public {
        // Deploy new token with transfers disabled
        BaseToken disabledToken = new BaseToken(
            "Disabled",
            "DIS",
            18,
            TOKEN_CAP,
            INITIAL_SUPPLY,
            false,
            false
        );

        // Grant operator role and transfer tokens to operator
        disabledToken.grantRole(disabledToken.OPERATOR_ROLE(), operator);
        disabledToken.transfer(operator, 100 ether); // Owner is also operator by default

        // Operator can transfer
        vm.prank(operator);
        disabledToken.transfer(alice, 50 ether);
        assertEq(disabledToken.balanceOf(alice), 50 ether);
    }

    function test_EnableTransfer() public {
        BaseToken disabledToken = new BaseToken(
            "Disabled",
            "DIS",
            18,
            TOKEN_CAP,
            INITIAL_SUPPLY,
            false,
            false
        );

        disabledToken.enableTransfer();
        assertTrue(disabledToken.transferEnabled());

        // Now anyone can transfer
        disabledToken.transfer(alice, 100 ether);
        assertEq(disabledToken.balanceOf(alice), 100 ether);
    }

    /*//////////////////////////////////////////////////////////////
                            MINTING TESTS
    //////////////////////////////////////////////////////////////*/

    function test_MinterCanMint() public {
        uint256 mintAmount = 500 ether;

        vm.prank(minter);
        token.mint(alice, mintAmount);

        assertEq(token.balanceOf(alice), mintAmount);
    }

    function test_RevertMintByNonMinter() public {
        vm.prank(alice);
        vm.expectRevert(CallerNotMinter.selector);
        token.mint(alice, 100 ether);
    }

    function test_RevertMintExceedsCap() public {
        uint256 remaining = TOKEN_CAP - INITIAL_SUPPLY;

        vm.prank(minter);
        vm.expectRevert(); // ERC20ExceededCap
        token.mint(alice, remaining + 1);
    }

    function test_FinishMinting() public {
        token.finishMinting();
        assertTrue(token.mintingFinished());
    }

    function test_RevertMintAfterFinished() public {
        token.finishMinting();

        vm.prank(minter);
        vm.expectRevert(MintingFinished.selector);
        token.mint(alice, 100 ether);
    }

    function test_RevertFinishMintingTwice() public {
        token.finishMinting();

        vm.expectRevert(MintingFinished.selector);
        token.finishMinting();
    }

    /*//////////////////////////////////////////////////////////////
                            BURNING TESTS
    //////////////////////////////////////////////////////////////*/

    function test_HolderCanBurn() public {
        uint256 burnAmount = 100 ether;
        uint256 balanceBefore = token.balanceOf(owner);

        token.burn(burnAmount);

        assertEq(token.balanceOf(owner), balanceBefore - burnAmount);
    }

    function test_BurnFromWithApproval() public {
        uint256 amount = 100 ether;
        token.transfer(alice, amount);

        vm.prank(alice);
        token.approve(owner, amount);

        token.burnFrom(alice, amount);
        assertEq(token.balanceOf(alice), 0);
    }

    /*//////////////////////////////////////////////////////////////
                             ROLE TESTS
    //////////////////////////////////////////////////////////////*/

    function test_OwnerHasDefaultAdminRole() public view {
        assertTrue(token.hasRole(token.DEFAULT_ADMIN_ROLE(), owner));
    }

    function test_OwnerHasMinterRole() public view {
        assertTrue(token.hasRole(token.MINTER_ROLE(), owner));
    }

    function test_OwnerHasOperatorRole() public view {
        assertTrue(token.hasRole(token.OPERATOR_ROLE(), owner));
    }

    function test_GrantRole() public {
        token.grantRole(token.MINTER_ROLE(), alice);
        assertTrue(token.hasRole(token.MINTER_ROLE(), alice));
    }

    function test_RevokeRole() public {
        token.grantRole(token.MINTER_ROLE(), alice);
        token.revokeRole(token.MINTER_ROLE(), alice);
        assertFalse(token.hasRole(token.MINTER_ROLE(), alice));
    }

    /*//////////////////////////////////////////////////////////////
                          ERC1363 TESTS
    //////////////////////////////////////////////////////////////*/

    function test_TransferAndCallToEOA() public {
        // Should work with EOA (no callback)
        token.transferAndCall(alice, 100 ether);
        assertEq(token.balanceOf(alice), 100 ether);
    }

    function test_ApproveAndCallToEOA() public {
        // Should work with EOA (no callback)
        token.approveAndCall(alice, 100 ether);
        assertEq(token.allowance(owner, alice), 100 ether);
    }

    /*//////////////////////////////////////////////////////////////
                        TOKEN RECOVER TESTS
    //////////////////////////////////////////////////////////////*/

    function test_RecoverERC20() public {
        // Deploy a dummy token and send it to the main token contract
        BaseToken dummyToken = new BaseToken(
            "Dummy",
            "DUM",
            18,
            1000 ether,
            1000 ether,
            true,
            true
        );

        // Owner has 1000 initially, send 500 to the main token contract
        dummyToken.transfer(address(token), 500 ether);
        assertEq(dummyToken.balanceOf(address(token)), 500 ether);
        assertEq(dummyToken.balanceOf(owner), 500 ether); // Owner now has 500

        // Recover the 500 from main token contract
        token.recoverERC20(address(dummyToken), 500 ether);
        assertEq(dummyToken.balanceOf(owner), 1000 ether); // Owner should have all 1000 back
    }

    /*//////////////////////////////////////////////////////////////
                             FUZZ TESTS
    //////////////////////////////////////////////////////////////*/

    function testFuzz_Transfer(uint256 amount) public {
        amount = bound(amount, 0, INITIAL_SUPPLY);
        token.transfer(alice, amount);
        assertEq(token.balanceOf(alice), amount);
    }

    function testFuzz_Mint(uint256 amount) public {
        uint256 remaining = TOKEN_CAP - INITIAL_SUPPLY;
        amount = bound(amount, 0, remaining);

        vm.prank(minter);
        token.mint(alice, amount);
        assertEq(token.balanceOf(alice), amount);
    }

    function testFuzz_Burn(uint256 amount) public {
        amount = bound(amount, 0, INITIAL_SUPPLY);
        token.burn(amount);
        assertEq(token.balanceOf(owner), INITIAL_SUPPLY - amount);
    }
}
