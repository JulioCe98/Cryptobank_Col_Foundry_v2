// SPDX-License-Identifier: MIT

pragma solidity 0.8.24;

import "forge-std/Test.sol";
import "../src/Cryptobank_col.sol";

contract CryptobankColTest is Test {
    CryptoBankCol bank;

    address firstUser = vm.addr(1);
    address secondUser = vm.addr(2);

    function setUp() public {
        bank = new CryptoBankCol();

        //Give 5 ether to the First user in each test
        vm.deal(firstUser, 5 ether);
    }

    //Unit testing

    function testDepositEther() public {
        vm.startPrank(firstUser);

        assert(firstUser.balance == 5000000000000000000);
        assert(address(bank).balance == 0);

        bank.depositEther{value: 1 ether}();

        //Check the user balance
        assert(firstUser.balance == 4000000000000000000);
        //Compare the value in Wei
        assert(address(bank).balance == 1000000000000000000);

        vm.stopPrank();
    }

    function testDepositEtherSeveralTimes() public {
        vm.startPrank(firstUser);

        bank.depositEther{value: 1 ether}();

        //Compare the value in Wei
        assert(address(bank).balance == 1000000000000000000);
        assert(bank.getUserBalance() == 1000000000000000000);

        bank.depositEther{value: 2 ether}();

        assert(address(bank).balance == 3000000000000000000);
        assert(bank.getUserBalance() == 3000000000000000000);

        vm.stopPrank();
    }

    function testWithdrawEther() public {
        vm.startPrank(firstUser);

        bank.depositEther{value: 1 ether}();
        assert(bank.getUserBalance() == 1000000000000000000);
        assert(address(bank).balance == 1000000000000000000);

        bank.withdrawEther(1000000000000000000);

        assert(address(bank).balance == 0);
        assert(bank.getUserBalance() == 0);
        //Check the user balance
        assert(firstUser.balance == 5000000000000000000);

        vm.stopPrank();
    }

    function cantWithdrawEther() public {
        vm.startPrank(firstUser);

        assert(bank.getUserBalance() == 0);

        vm.expectRevert();
        bank.withdrawEther(1000000000000000000);

        vm.stopPrank();
    }

    function testTransferEther() public {
        vm.startPrank(firstUser);

        bank.depositEther{value: 1 ether}();

        //Transfer 0.5 ether to userTwo
        bank.transferEther(secondUser, 500000000000000000);

        uint firstUserBalance = bank.getUserBalance();
        assert(firstUserBalance == 500000000000000000);

        vm.stopPrank();

        vm.startPrank(secondUser);

        uint secondUserBalance = bank.getUserBalance();
        assert(secondUserBalance == 500000000000000000);

        vm.stopPrank();
    }

    function testCantTransferEtherInsufficientBalance() public {
        vm.startPrank(firstUser);

        assert(bank.getUserBalance() == 0);

        vm.expectRevert();
        //Transfer 0.5 ether to userTwo
        bank.transferEther(secondUser, 500000000000000000);

        vm.stopPrank();
    }

    function testCantTransferEtherSameAddress() public {
        vm.startPrank(firstUser);

        bank.depositEther{value: 1 ether}();

        assert(bank.getUserBalance() == 1000000000000000000);

        vm.expectRevert();
        //Transfer 0.5 ether to same account
        bank.transferEther(firstUser, 500000000000000000);

        vm.stopPrank();
    }

    function testCantTransferEtherAddress0() public {
        vm.startPrank(firstUser);

        bank.depositEther{value: 1 ether}();

        assert(bank.getUserBalance() == 1000000000000000000);

        vm.expectRevert();
        //Transfer 0.5 ether to Address 0
        bank.transferEther(address(0), 500000000000000000);

        vm.stopPrank();
    }

    function testStakeEther() public {
        vm.startPrank(firstUser);

        bank.depositEther{value: 1 ether}();

        bank.stakeEther(1000000000000000000);

        assert(bank.getUserBalance() == 0);
        assert(bank.getMyBalanceInStaking() == 1000000000000000000);

        vm.stopPrank();
    }

    function testCantStakeEtherInsufficientBalance() public {
        vm.startPrank(firstUser);

        assert(bank.getUserBalance() == 0);

        vm.expectRevert();
        bank.stakeEther(1000000000000000000);

        vm.stopPrank();
    }

    function testUnStakeEther() public {
        vm.startPrank(firstUser);

        bank.depositEther{value: 1 ether}();
        assert(bank.getUserBalance() == 1000000000000000000);

        bank.stakeEther(1000000000000000000);
        assert(bank.getUserBalance() == 0);
        assert(bank.getMyBalanceInStaking() == 1000000000000000000);

        bank.unStakeEther(1000000000000000000);
        assert(bank.getUserBalance() == 1000000000000000000);
        assert(bank.getMyBalanceInStaking() == 0);

        vm.stopPrank();
    }

    function testCantUnStakeEther() public {
        vm.startPrank(firstUser);

        vm.expectRevert();
        bank.unStakeEther(1000000000000000000);

        vm.stopPrank();
    }

    function testGiveStakeRewardsPerDay() public {
        vm.startPrank(firstUser);
        bank.depositEther{value: 1 ether}();
        bank.stakeEther(1000000000000000000);
        vm.stopPrank();

        vm.deal(secondUser, 5 ether);
        vm.startPrank(secondUser);
        bank.depositEther{value: 2 ether}();
        bank.stakeEther(2000000000000000000);

        vm.stopPrank();

        bank.giveStakeRewardsPerDay();

        vm.startPrank(firstUser);
        assert(bank.getMyBalanceInStaking() > 1000000000000000000);
        vm.stopPrank();

        vm.startPrank(secondUser);
        assert(bank.getMyBalanceInStaking() > 2000000000000000000);
        vm.stopPrank();
    }

    function testCantGiveStakeRewardsPerDayNotAdmin() public {
        vm.startPrank(firstUser);

        vm.expectRevert();
        bank.giveStakeRewardsPerDay();

        vm.stopPrank();
    }

    function testGetUserBalance() public {
        vm.startPrank(firstUser);

        bank.depositEther{value: 2 ether}();
        uint firstUserBalance = bank.getUserBalance();
        assert(firstUserBalance == 2000000000000000000);

        vm.stopPrank();
    }

    function testGetMyBalanceInStaking() public {
        vm.startPrank(firstUser);

        bank.depositEther{value: 1 ether}();
        bank.stakeEther(1000000000000000000);

        assert(bank.getMyBalanceInStaking() == 1000000000000000000);

        vm.stopPrank();
    }

    //Fuzzing testing

    function testFuzzingDepositEther(address user_, uint amount_) public {
        vm.assume(amount_ > 0 && amount_ < 5 ether);

        vm.startPrank(user_);

        vm.deal(user_, 5 ether);

        bank.depositEther{value: amount_}();
        assert(address(bank).balance == amount_);
        assert(bank.getUserBalance() == amount_);

        vm.stopPrank();
    }

    function testFuzzingWithdrawEther(address user_, uint amount_) public {
        vm.assume(amount_ > 0 && amount_ < 5 ether);

        vm.startPrank(user_);

        vm.deal(user_, 5 ether);
        bank.depositEther{value: amount_}();

        assert(address(bank).balance == amount_);

        uint userBalance = user_.balance;
        uint bankBalance = address(bank).balance;

        if (
            user_ == address(0) || user_ == address(this) || isContract(user_)
        ) {
            vm.expectRevert();
            bank.withdrawEther(amount_);
        } else {
            bank.withdrawEther(amount_);
            assert(user_.balance == (userBalance + amount_));
            assert(address(bank).balance == (bankBalance - amount_));
        }
        vm.stopPrank();
    }

    // helper: isContract
    function isContract(address addr) internal view returns (bool) {
        uint256 size;
        assembly {
            size := extcodesize(addr)
        }
        return size > 0;
    }

    function testFuzzingTransferEther(
        address user_,
        address to_,
        uint amount_
    ) public {
        vm.assume(amount_ > 0 && amount_ < 5 ether);

        vm.startPrank(user_);

        vm.deal(user_, 5 ether);
        bank.depositEther{value: amount_}();

        uint userBalance = bank.getUserBalance();

        if (user_ == to_ || to_ == address(0)) {
            vm.expectRevert();
            bank.transferEther(to_, amount_);
        } else {
            bank.transferEther(to_, amount_);
            assert(bank.getUserBalance() == (userBalance - amount_));

            vm.stopPrank();

            vm.startPrank(to_);
            assert(bank.getUserBalance() == amount_);
        }
        vm.stopPrank();
    }

    function testFuzzingStakeEther(
        address user_,
        uint amount_,
        uint amountToStake_
    ) public {
        vm.assume(amount_ > 0 && amount_ < 5 ether);
        vm.assume(amountToStake_ < amount_);

        vm.startPrank(user_);

        vm.deal(user_, 5 ether);
        bank.depositEther{value: amount_}();

        uint userBalance = bank.getUserBalance();
        bank.stakeEther(amountToStake_);

        assert(bank.getUserBalance() == (userBalance - amountToStake_));
        assert(bank.getMyBalanceInStaking() == amountToStake_);

        vm.stopPrank();
    }

    function testFuzzingUnStakeEther(
        address user_,
        uint amount_,
        uint amountToStake_
    ) public {
        vm.assume(amount_ > 0 && amount_ < 5 ether);
        vm.assume(amountToStake_ < amount_);

        vm.startPrank(user_);

        vm.deal(user_, 5 ether);
        bank.depositEther{value: amount_}();

        uint userBalance = bank.getUserBalance();
        bank.stakeEther(amountToStake_);
        uint userStakingBalance = bank.getMyBalanceInStaking();
        assert(userStakingBalance == amountToStake_);

        bank.unStakeEther(amountToStake_);
        assert(
            bank.getMyBalanceInStaking() ==
                (userStakingBalance - amountToStake_)
        );
        assert(bank.getUserBalance() == userBalance);

        vm.stopPrank();
    }

    function testFuzzingGiveStakeRewardsPerDay(
        address firstUser_,
        address secondUser_,
        uint amountOne_,
        uint amountTwo_,
        uint amountToStakeOne_,
        uint amountToStakeTwo_
    ) public {
        vm.assume(amountOne_ > 0 && amountOne_ < 5 ether);
        vm.assume(amountToStakeOne_ > 0 && amountToStakeOne_ < amountOne_);

        vm.assume(amountTwo_ > 0 && amountTwo_ < 10 ether);
        vm.assume(amountToStakeTwo_ > 0 && amountToStakeTwo_ < amountTwo_);

        vm.deal(firstUser_, 5 ether);
        vm.deal(secondUser_, 10 ether);

        vm.startPrank(firstUser_);
        bank.depositEther{value: amountOne_}();
        bank.stakeEther(amountToStakeOne_);
        vm.stopPrank();

        vm.startPrank(secondUser_);
        bank.depositEther{value: amountTwo_}();
        bank.stakeEther(amountToStakeTwo_);
        vm.stopPrank();

        bank.giveStakeRewardsPerDay();

        vm.startPrank(firstUser_);
        console.log(bank.getMyBalanceInStaking());
        assert(bank.getMyBalanceInStaking() > amountToStakeOne_);
        vm.stopPrank();

        vm.startPrank(secondUser_);
        assert(bank.getMyBalanceInStaking() > amountToStakeTwo_);
        vm.stopPrank();
    }
}
