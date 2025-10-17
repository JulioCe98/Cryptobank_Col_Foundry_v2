# 🇨🇴 CryptoBank Colombia

**CryptoBank Colombia** is a smart contract built in Solidity that allows users to **deposit, withdraw, transfer, and stake Ether**, with daily **reward distribution** and secure balance management using `mapping` and `EnumerableMap` structures.

---

## 🧱 Main Features

| Feature | Description |
|----------|--------------|
| 💰 **Deposits** | Users can deposit Ether into their accounts. |
| 💸 **Withdrawals** | Users can withdraw available funds. |
| 🔁 **Transfers** | Transfer Ether to other registered users with address validation. |
| 💎 **Staking** | Stake Ether to earn daily rewards. |
| 🎁 **Rewards** | Daily reward distribution to stakers. |
| 🔒 **Security** | Uses modifiers to validate balances and addresses before execution. |

---

## ⚙️ Variables and Data Structures

| Variable | Type | Description |
|-----------|------|-------------|
| `userBalances` | `mapping(address => uint256)` | Stores each user's standard Ether balance. |
| `stakingBalances` | `EnumerableMap.AddressToUintMap` | Enumerable structure storing users' staking balances in Ether. |

---

## 🧩 Modifiers

| Modifier | Description |
|-----------|--------------|
| `enoughBalance(uint amount_)` | Ensures the user has enough balance to perform an operation. |
| `enoughStakedBalance(uint amount_)` | Verifies that the user has enough staked Ether to unstake. |
| `isValidAddress(address to_)` | Validates that the destination address is **not the zero address** and **not the sender’s own address**. |

---

## 🚀 Core Functions

### 💰 `depositEther() external payable`
Allows the user to deposit Ether into their account.  
Updates their balance in `userBalances`.

---

### 💸 `withdrawEther(uint amount_) public enoughBalance(amount_)`
Withdraws Ether from the user’s available balance.  
Uses the `enoughBalance` modifier to ensure sufficient funds.

---

### 🔁 `transferEther(address to_, uint amount_) public isValidAddress(to_) enoughBalance(amount_)`
Transfers Ether internally between users.  
Validates that:
- The destination is **not address(0)**
- The sender **cannot send to themselves**

---

### 💎 `stakeEther(uint amount_) public enoughBalance(amount_)`
Moves part of the user’s balance into staking (`stakingBalances`).  
Used to participate in daily reward distribution.

---

### 🪙 `unStakeEther(uint amount_) public enoughStakedBalance(amount_)`
Unstakes part or all of the user’s staked Ether, returning it to their regular balance.

---

### 🎁 `giveStakeRewardsPerDay() public onlyOwner`
Owner-only function to distribute daily rewards to all stakers.  
Iterates through `stakingBalances` using `EnumerableMap`.

---

### 🔍 `getUserBalance() public view returns (uint userBalance)`
Returns the user’s normal (non-staked) Ether balance.

---

### 🔎 `getMyBalanceInStaking() public view returns (uint userBalance)`
Returns the total amount of Ether the user currently has staked.

---

## 🧪 Security and Validation

- Uses modifiers to prevent invalid operations or insufficient balances.  
- `isValidAddress` prevents self-transfers and transfers to the zero address.  
- `onlyOwner` ensures that only the contract owner can distribute staking rewards.

---

## 🧰 Development Setup

| Tool | Recommended Version |
|-------|----------------------|
| **Solidity** | `^0.8.24` |
| **Foundry** | Popular Solidity framework |
| **OpenZeppelin Contracts** | (for `EnumerableMap` and `Ownable`) |

---

## 💻 Example Flow

1. The user **deposits Ether** → their balance increases in `userBalances`.  
2. The user **stakes Ether** → it moves to `stakingBalances`.  
3. The **owner** calls `giveStakeRewardsPerDay()` → daily rewards are distributed.  
4. The user can **unstake** (`unStakeEther`) or **withdraw** (`withdrawEther`).  
5. Users can also **transfer Ether** to each other (`transferEther`).  


---

## 🧪 Testing using Foundry 

- I migrate the previous Cryptobank project to Foundry and I added tests like:
- `unit testing` to test specific cases.
- `fuzzing testing` ensures that the contract was tested in multiple scenarios.


---


## 🧠 Author

**CryptoBank Colombia 🇨🇴**  
Developed by **Julio**, with the mission of building secure and transparent blockchain-based financial tools.

---

## 📜 License

This project is licensed under the **MIT License** — feel free to use, modify, and share.

---

✨ *"Building Colombia’s decentralized financial future — one block at a time."* 🇨🇴⚡