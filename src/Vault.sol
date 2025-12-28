// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

contract Vault {
    error NotEnoughETH();
    error CannotWithdrawYet();
    error TransferFailed();

    struct LockBox {
        uint256 amount; // First idea is to create a vault box, and for a vault box we need amount and unlock time
        uint256 unlockTime;
    }

    mapping(address => LockBox) private lockBoxes; // then the idea of many users having their own vault box comes in, so we use mapping

    function deposit(uint256 unlocktime) external payable {
        // then think of the conditions for deposit, amount should have value and unlock time be in future
        //require(msg.value > 0, "Amount should be greater than 0");
        if (msg.value == 0) {
            revert NotEnoughETH(); // less gas than require with string
        }
        if (unlocktime < block.timestamp) {
            revert TransferFailed();
        } // unlock time should be in future
        lockBoxes[msg.sender] = LockBox(msg.value, unlocktime); // we map every user to their lockbox
    }

    function withdraw() external {
        // before withdrawing think of the conditions and before this we need create a local variable to store the lockbox
        // checks
        LockBox memory userbox = lockBoxes[msg.sender]; // we need to get the lockbox of the user who is withdrawing
        if (userbox.unlockTime > block.timestamp) {
            revert CannotWithdrawYet();
        }
        if (userbox.amount == 0) {
            revert NotEnoughETH();
        }
        // effects
        //uint256 amountToWithdraw = userbox.amount; // we create a local variable to store the amount to withdraw. A security step!
        lockBoxes[msg.sender].amount = 0; // we set the amount to 0 so that the user cannot withdraw again
        lockBoxes[msg.sender].unlockTime = 0; // we set the unlock time to 0 as well

        // interactions
        (bool success, ) = msg.sender.call{value: userbox.amount}("");
        if (!success) {
            revert TransferFailed();
        }
    }
}
