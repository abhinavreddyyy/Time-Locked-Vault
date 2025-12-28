# Time Locked Vault
A Smart Contract which allow users to deposit ETH and withdraw it only after a user-fixed unlock time, with no admin control.

## User actions
1) A user can deposit ETH
2) The user creates a lock until a future timestamp
3) User can withdraw only after unlock time
4) Users can have multiple deposits
5) Can view the Balance

## Rules
1) Cannot deposit zero ETH
2) Unlock time must be in future
3) Cannot withdraw early
4) Cannot withdraw zero balance
5) Only depositer can withdraw the funds

## Functions
1) deposit(uint256 unlockTime) payable
2) withdraw()