// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/structs/EnumerableMap.sol";

contract CryptoBankCol is Ownable {
    using EnumerableMap for EnumerableMap.AddressToUintMap;

    mapping(address => uint amount) userBalances;
    EnumerableMap.AddressToUintMap stakingBalances;

    //0.2% * 1e18
    // uint rewardRatePerDay = 2e15;

    modifier enoughBalance(uint amount_) {
        _enoughBalance(amount_);
        _;
    }

    modifier enoughStakedBalance(uint amount_) {
        _enoughStakedBalance(amount_);
        _;
    }

    modifier isValidAddress(address to_) {
        _isValidAddress(to_);
        _;
    }

    constructor() Ownable(msg.sender) {}

    function depositEther() public payable {
        userBalances[msg.sender] += msg.value;
    }

    function withdrawEther(uint amount_) public enoughBalance(amount_) {
        //Applying CEI pattern
        userBalances[msg.sender] -= amount_;
        (bool transactionResult, ) = msg.sender.call{value: amount_}("");
        require(transactionResult, "Transaction failed");
    }

    function transferEther(
        address to_,
        uint amount_
    ) public isValidAddress(to_) enoughBalance(amount_) {
        userBalances[msg.sender] -= amount_;
        userBalances[to_] += amount_;
    }

    function stakeEther(uint amount_) public enoughBalance(amount_) {
        userBalances[msg.sender] -= amount_;
        stakingBalances.set(msg.sender, getMyBalanceInStaking() + amount_);
    }

    function unStakeEther(uint amount_) public enoughStakedBalance(amount_) {
        uint newStakingBalance = getMyBalanceInStaking() - amount_;
        if (newStakingBalance == 0) {
            stakingBalances.remove(msg.sender);
        } else {
            stakingBalances.set(msg.sender, newStakingBalance);
        }

        userBalances[msg.sender] += amount_;
    }

    function giveStakeRewardsPerDay() public onlyOwner {
        for (uint i = 0; i < stakingBalances.length(); i++) {
            (address userAddress, uint currentAmount) = stakingBalances.at(i);
            //First version: add +10 wei
            stakingBalances.set(userAddress, currentAmount + 10);
            //Second version: keep adding to an extra mapping until get 1 wei
            //ex:
            // uint256 partial = currentAmount * rewardRatePerDay;
            // accruedRewards[user] += partial;

            // when gets at least 1e18 → convert into 1 real wei
            // uint256 realReward = accruedRewards[user] / 1e18;
            // if (realReward > 0) {
        }
    }

    function getUserBalance() public view returns (uint userBalance) {
        userBalance = userBalances[msg.sender];
    }

    function getMyBalanceInStaking() public view returns (uint userBalance) {
        userBalance = stakingBalances.contains(msg.sender)
            ? stakingBalances.get(msg.sender)
            : 0;
    }

    function _enoughBalance(uint amount_) internal view {
        require(getUserBalance() >= amount_, "Insufficient balance");
    }

    function _isValidAddress(address to_) internal view {
        require(to_ != address(0) && to_ != msg.sender, "Invalid address");
    }

    function _enoughStakedBalance(uint amount_) internal view {
        require(
            getMyBalanceInStaking() >= amount_,
            "Insufficient staked balance"
        );
    }
}
