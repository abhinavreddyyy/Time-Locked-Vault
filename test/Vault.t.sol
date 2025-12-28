// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Test, console} from "forge-std/Test.sol";
import {Vault} from "../src/Vault.sol";

contract VaultTest is Test {
    Vault public vault;
    uint256 public constant DEPOSIT_AMOUNT = 1 ether;
    uint256 public constant TIME_LOCK = 1 days;
    address public USER = makeAddr("user");

    function setUp() public {
        vault = new Vault();
        vm.deal(USER, 10 ether); // Fund the USER address with 10 ether
    }

    function testDepositAndWithdraw() public {
        // 1. Deposit
        vm.prank(USER);
        vault.deposit{value: DEPOSIT_AMOUNT}(TIME_LOCK); // Deposit 1 ether with a time lock of 1 day

        // 2. Wrap time
        vm.warp(block.timestamp + TIME_LOCK + 1); // Fast forward time by TIME_LOCK + 1 second
        vm.prank(USER);
        vault.withdraw(); // Withdraw the deposited amount
        assertEq(USER.balance, 10 ether); // Check that USER balance is back to 10 ether
    }

    function testCannotWithdrawWithoutDeposit() public {
        vm.expectRevert(Vault.NotEnoughETH.selector); // Expect revert due to no deposit
        vm.prank(USER);
        vault.withdraw();
    }

    function testCannotWithdrawBeforeUnlockTime() public {
        vm.prank(USER);
        vault.deposit{value: DEPOSIT_AMOUNT}(TIME_LOCK); // Deposit 1 ether with a time lock of 1 day
        vm.warp(block.timestamp + (TIME_LOCK - 1 hours)); // Fast forward time by less than TIME_LOCK
        vm.expectRevert(Vault.CannotWithdrawYet.selector); // Expect revert due to unlock time not reached
        vm.prank(USER);
        vault.withdraw();
    }

    function testCannotDepositZeroETH() public {
        vm.expectRevert(Vault.NotEnoughETH.selector); // Expect revert due to zero deposit
        vm.prank(USER);
        vault.deposit{value: 0}(TIME_LOCK);
    }

    function testCannotDepositWithPastUnlockTime() public {
        vm.expectRevert(Vault.TransferFailed.selector); // Expect revert due to past unlock time
        vm.prank(USER);
        vault.deposit{value: DEPOSIT_AMOUNT}(block.timestamp - 1); // Past unlock time
    }
}
