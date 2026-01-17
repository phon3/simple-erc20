// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test, console} from "forge-std/Test.sol";
import {SimpleToken} from "../src/SimpleToken.sol";

/**
 * @title SimpleToken Test Suite
 * @notice Comprehensive tests for SimpleToken ERC20 contract
 */
contract SimpleTokenTest is Test {
    SimpleToken public token;

    address public owner;
    address public alice;
    address public bob;

    uint256 public constant INITIAL_SUPPLY = 1_000_000 ether; // 1M tokens
    string public constant TOKEN_NAME = "Simple Token";
    string public constant TOKEN_SYMBOL = "SMPL";

    /*//////////////////////////////////////////////////////////////
                                SETUP
    //////////////////////////////////////////////////////////////*/

    function setUp() public {
        owner = address(this);
        alice = makeAddr("alice");
        bob = makeAddr("bob");

        token = new SimpleToken(TOKEN_NAME, TOKEN_SYMBOL, INITIAL_SUPPLY);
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

    function test_DeploymentSetsCorrect18Decimals() public view {
        assertEq(token.decimals(), 18);
    }

    function test_DeploymentMintsInitialSupplyToDeployer() public view {
        assertEq(token.balanceOf(owner), INITIAL_SUPPLY);
    }

    function test_DeploymentSetsTotalSupply() public view {
        assertEq(token.totalSupply(), INITIAL_SUPPLY);
    }

    function test_DeploymentSetsOwner() public view {
        assertEq(token.owner(), owner);
    }

    function test_DeploymentWithZeroSupply() public {
        SimpleToken zeroToken = new SimpleToken("Zero", "ZERO", 0);
        assertEq(zeroToken.totalSupply(), 0);
        assertEq(zeroToken.balanceOf(address(this)), 0);
    }

    /*//////////////////////////////////////////////////////////////
                           TRANSFER TESTS
    //////////////////////////////////////////////////////////////*/

    function test_TransferTokens() public {
        uint256 amount = 100 ether;

        token.transfer(alice, amount);

        assertEq(token.balanceOf(alice), amount);
        assertEq(token.balanceOf(owner), INITIAL_SUPPLY - amount);
    }

    function test_TransferEmitsEvent() public {
        uint256 amount = 100 ether;

        vm.expectEmit(true, true, false, true);
        emit Transfer(owner, alice, amount);

        token.transfer(alice, amount);
    }

    function test_TransferFromWithApproval() public {
        uint256 amount = 100 ether;

        token.transfer(alice, amount);

        vm.prank(alice);
        token.approve(bob, amount);

        vm.prank(bob);
        token.transferFrom(alice, bob, amount);

        assertEq(token.balanceOf(bob), amount);
        assertEq(token.balanceOf(alice), 0);
    }

    function test_RevertTransferInsufficientBalance() public {
        vm.prank(alice);
        vm.expectRevert();
        token.transfer(bob, 1 ether);
    }

    function test_TransferToSelf() public {
        uint256 balanceBefore = token.balanceOf(owner);
        token.transfer(owner, 100 ether);
        assertEq(token.balanceOf(owner), balanceBefore);
    }

    function test_TransferZeroAmount() public {
        token.transfer(alice, 0);
        assertEq(token.balanceOf(alice), 0);
    }

    /*//////////////////////////////////////////////////////////////
                            MINTING TESTS
    //////////////////////////////////////////////////////////////*/

    function test_OwnerCanMint() public {
        uint256 mintAmount = 500 ether;

        token.mint(alice, mintAmount);

        assertEq(token.balanceOf(alice), mintAmount);
        assertEq(token.totalSupply(), INITIAL_SUPPLY + mintAmount);
    }

    function test_MintEmitsTokensMintedEvent() public {
        uint256 mintAmount = 500 ether;

        vm.expectEmit(true, false, false, true);
        emit TokensMinted(alice, mintAmount);

        token.mint(alice, mintAmount);
    }

    function test_RevertMintByNonOwner() public {
        vm.prank(alice);
        vm.expectRevert();
        token.mint(alice, 100 ether);
    }

    function test_RevertMintToZeroAddress() public {
        vm.expectRevert(SimpleToken.MintToZeroAddress.selector);
        token.mint(address(0), 100 ether);
    }

    function test_RevertMintZeroAmount() public {
        vm.expectRevert(SimpleToken.MintAmountZero.selector);
        token.mint(alice, 0);
    }

    /*//////////////////////////////////////////////////////////////
                            BURNING TESTS
    //////////////////////////////////////////////////////////////*/

    function test_HolderCanBurnOwnTokens() public {
        uint256 burnAmount = 100 ether;
        uint256 supplyBefore = token.totalSupply();

        token.burn(burnAmount);

        assertEq(token.balanceOf(owner), INITIAL_SUPPLY - burnAmount);
        assertEq(token.totalSupply(), supplyBefore - burnAmount);
    }

    function test_BurnFromWithApproval() public {
        uint256 amount = 100 ether;

        token.transfer(alice, amount);

        vm.prank(alice);
        token.approve(owner, amount);

        token.burnFrom(alice, amount);

        assertEq(token.balanceOf(alice), 0);
    }

    function test_RevertBurnMoreThanBalance() public {
        vm.expectRevert();
        token.burn(INITIAL_SUPPLY + 1);
    }

    /*//////////////////////////////////////////////////////////////
                           PAUSABLE TESTS
    //////////////////////////////////////////////////////////////*/

    function test_OwnerCanPause() public {
        token.pause();
        assertTrue(token.paused());
    }

    function test_OwnerCanUnpause() public {
        token.pause();
        token.unpause();
        assertFalse(token.paused());
    }

    function test_RevertTransferWhenPaused() public {
        token.pause();

        vm.expectRevert();
        token.transfer(alice, 100 ether);
    }

    function test_RevertPauseByNonOwner() public {
        vm.prank(alice);
        vm.expectRevert();
        token.pause();
    }

    function test_RevertUnpauseByNonOwner() public {
        token.pause();

        vm.prank(alice);
        vm.expectRevert();
        token.unpause();
    }

    function test_TransferWorksAfterUnpause() public {
        token.pause();
        token.unpause();

        token.transfer(alice, 100 ether);
        assertEq(token.balanceOf(alice), 100 ether);
    }

    /*//////////////////////////////////////////////////////////////
                        ACCESS CONTROL TESTS
    //////////////////////////////////////////////////////////////*/

    function test_OwnershipTransferTwoStep() public {
        token.transferOwnership(alice);

        // Still owner until accepted
        assertEq(token.owner(), owner);

        vm.prank(alice);
        token.acceptOwnership();

        assertEq(token.owner(), alice);
    }

    function test_RevertAcceptOwnershipByNonPending() public {
        token.transferOwnership(alice);

        vm.prank(bob);
        vm.expectRevert();
        token.acceptOwnership();
    }

    function test_PendingOwnerCanBeReset() public {
        token.transferOwnership(alice);
        token.transferOwnership(bob);

        vm.prank(alice);
        vm.expectRevert();
        token.acceptOwnership();

        vm.prank(bob);
        token.acceptOwnership();
        assertEq(token.owner(), bob);
    }

    /*//////////////////////////////////////////////////////////////
                             FUZZ TESTS
    //////////////////////////////////////////////////////////////*/

    function testFuzz_Transfer(uint256 amount) public {
        amount = bound(amount, 0, INITIAL_SUPPLY);

        token.transfer(alice, amount);

        assertEq(token.balanceOf(alice), amount);
        assertEq(token.balanceOf(owner), INITIAL_SUPPLY - amount);
    }

    function testFuzz_Mint(address to, uint256 amount) public {
        vm.assume(to != address(0));
        amount = bound(amount, 1, type(uint128).max);

        token.mint(to, amount);

        assertEq(token.balanceOf(to), amount);
    }

    function testFuzz_Burn(uint256 amount) public {
        amount = bound(amount, 0, INITIAL_SUPPLY);

        token.burn(amount);

        assertEq(token.balanceOf(owner), INITIAL_SUPPLY - amount);
        assertEq(token.totalSupply(), INITIAL_SUPPLY - amount);
    }

    function testFuzz_Approve(address spender, uint256 amount) public {
        vm.assume(spender != address(0));

        token.approve(spender, amount);

        assertEq(token.allowance(owner, spender), amount);
    }

    /*//////////////////////////////////////////////////////////////
                              EVENTS
    //////////////////////////////////////////////////////////////*/

    event Transfer(address indexed from, address indexed to, uint256 value);
    event TokensMinted(address indexed to, uint256 amount);
}
