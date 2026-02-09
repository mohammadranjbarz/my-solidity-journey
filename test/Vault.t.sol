// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import "forge-std/Test.sol";
import "../src/Vault.sol";

contract VaultTest is Test {
    Vault vault;

    function setUp() public {
        vault = new Vault();
    }

    // Allows this test contract to receive ETH during withdraw tests
    receive() external payable {}

    // ----------------------------------------
    // 1. Single user deposit and full withdrawal
    function testDepositWithdraw() public {
        vm.deal(address(this), 10 ether);

        vault.deposit{value: 2 ether}();

        uint256 userShares = vault.shares(address(this));
        vault.withdraw(userShares);

        assertEq(address(this).balance, 10 ether);
    }

    // ----------------------------------------
    // 2. Two users deposit equal amounts and receive equal shares
    function testTwoUsersEqualDeposit() public {
        address user1 = address(0x1);
        address user2 = address(0x2);

        vm.deal(user1, 10 ether);
        vm.deal(user2, 10 ether);

        vm.prank(user1);
        vault.deposit{value: 2 ether}();

        vm.prank(user2);
        vault.deposit{value: 2 ether}();

        assertEq(vault.shares(user1), vault.shares(user2));
        assertEq(vault.totalShares(), 4 ether);
    }

    // ----------------------------------------
    // 3. Two users deposit different amounts
    function testTwoUsersDifferentDeposit() public {
        address user1 = address(0x1);
        address user2 = address(0x2);

        vm.deal(user1, 10 ether);
        vm.deal(user2, 10 ether);

        vm.prank(user1);
        vault.deposit{value: 1 ether}();

        vm.prank(user2);
        vault.deposit{value: 3 ether}();

        assertEq(vault.totalShares(), 4 ether);
        assertEq(vault.shares(user2), 3 * vault.shares(user1));
    }

    // ----------------------------------------
    // 4. One user's withdrawal does not affect another user's shares
    function testOneUserWithdrawDoesNotAffectOthers() public {
        address user1 = address(0x1);
        address user2 = address(0x2);

        vm.deal(user1, 10 ether);
        vm.deal(user2, 10 ether);

        vm.prank(user1);
        vault.deposit{value: 2 ether}();

        vm.prank(user2);
        vault.deposit{value: 2 ether}();

        vm.prank(user1);
        uint256 shares = vault.shares(user1);

        vm.prank(user1);
        vault.withdraw(shares);

        assertEq(vault.shares(user1), 0);
        assertEq(vault.shares(user2), 2 ether);
    }

    // ----------------------------------------
    // 5. Total shares equals the sum of all user shares
    function testTotalSharesEqualsSumOfUserShares() public {
        address user1 = address(0x1);
        address user2 = address(0x2);
        address user3 = address(0x3);

        vm.deal(user1, 10 ether);
        vm.deal(user2, 10 ether);
        vm.deal(user3, 10 ether);

        vm.prank(user1);
        vault.deposit{value: 2 ether}();

        vm.prank(user2);
        vault.deposit{value: 3 ether}();

        vm.prank(user3);
        vault.deposit{value: 5 ether}();

        uint256 sumShares =
            vault.shares(user1) +
            vault.shares(user2) +
            vault.shares(user3);

        assertEq(sumShares, vault.totalShares());
    }

    // ----------------------------------------
    // 6. User claimable ETH is proportional to their shares
    function testUserBalanceCalculation() public {
        address user1 = address(0x1);
        address user2 = address(0x2);

        vm.deal(user1, 10 ether);
        vm.deal(user2, 10 ether);

        vm.prank(user1);
        vault.deposit{value: 2 ether}();

        vm.prank(user2);
        vault.deposit{value: 3 ether}();

        uint256 user1Eth =
            (vault.shares(user1) * address(vault).balance) / vault.totalShares();

        uint256 user2Eth =
            (vault.shares(user2) * address(vault).balance) / vault.totalShares();

        assertEq(user1Eth + user2Eth, address(vault).balance);
    }

    // ----------------------------------------
    // 7. Vault balance can differ from total shares when extra ETH is added
    function testSharesVsVaultBalanceWithExtraETH() public {
        address user1 = address(0x1);
        address user2 = address(0x2);

        vm.deal(user1, 10 ether);
        vm.deal(user2, 10 ether);

        vm.prank(user1);
        vault.deposit{value: 2 ether}();

        vm.prank(user2);
        vault.deposit{value: 3 ether}();

        // Send ETH directly to the vault to simulate yield or rewards
        payable(address(vault)).transfer(5 ether);

        uint256 vaultBalance = address(vault).balance;
        uint256 totalShares = vault.totalShares();

        assertTrue(totalShares != vaultBalance);

        uint256 user1Eth =
            (vault.shares(user1) * vaultBalance) / totalShares;

        uint256 user2Eth =
            (vault.shares(user2) * vaultBalance) / totalShares;

        assertEq(user1Eth + user2Eth, vaultBalance);
    }
}
