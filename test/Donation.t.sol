pragma solidity ^0.8.3;

import {Test, console} from "forge-std/Test.sol";
import {Donation} from "../src/Donation.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

contract DonationTest is Test {
    Donation donation;
    event  DonationReceived(address indexed donor, uint256 amount);
    event  Withdrawn(address indexed owner, uint256 amount);

    receive() external payable {}

    function setUp() public{
        donation = new Donation();
    }


    function test_GetDonation() public {
        vm.deal(address(this), 10 ether);
        (bool success, ) = address(donation).call{value: 1 ether}("");
        require(success, "Transfer Failed");
        assertEq(donation.getDonation(address(this)), 1 ether);
    }

    function test_MultipleGetDonations() public {
        vm.deal(address(this), 10 ether);
        (bool success, ) = address(donation).call{value: 1 ether}("");
        require(success, "First tx failed");
        (bool success2, ) = address(donation).call{value:3 ether}("");
        require(success2, "Second tx failed");
        console.log('address(this) value.....', donation.getDonation(address(this)));
        assertEq(donation.getDonation(address(this)), 4 ether);
    }

    function test_Withdraw()public {
        vm.deal(address(this), 10 ether);
        address(donation).call{value:2 ether}("");
        assertEq(address(donation).balance, 2 ether);
        vm.deal(address(this), 8 ether);
        donation.withdraw();
        assertEq(address(donation).balance, 0);
        assertEq(address(this).balance, 10 ether);
    }

    function test_notOwnerTryToWithdraw() public {
        vm.deal(address(this), 10 ether);
        address(donation).call{value: 3 ether}('');
        assertEq(address(donation).balance, 3 ether);
        address randomUser = address(0x1234);
        console.log('randomUser***', randomUser);
        vm.prank(randomUser);
        vm.expectRevert(abi.encodeWithSelector(Ownable.OwnableUnauthorizedAccount.selector, randomUser));
        donation.withdraw();
    }

    function test_EmitDonationReceived() public {
        vm.deal(address(this), 10 ether);
        vm.expectEmit(true, false, false, true);
        emit DonationReceived(address(this), 2 ether);
        address(donation).call{value: 2 ether}("");
    }

    function testEmitWithdrawnEvent() public {
        vm.deal(address(this), 10 ether);
        address(donation).call{value: 2 ether}("");
        vm.expectEmit(true, false, false, true);
        emit Withdrawn(address(this), 2 ether);
        donation.withdraw();
    }

    function testAddDonor() public {
        vm.deal(address(this), 10 ether);
        assertEq(donation.getDonors().length, 0);
        address(donation).call{value: 2 ether}("");
        assertEq(donation.getDonors()[0], address(this));
    }

    function testNoDuplicateDonors() public{
        vm.deal(address(this), 10 ether);
        assertEq(donation.getDonors().length, 0);
        address(donation).call{value:2 ether}("");
        assertEq(donation.getDonors().length, 1);
        address(donation).call{value:1 ether}("");
        assertEq(donation.getDonors().length, 1);
    }

    function testInvalidDonationAmount() public{
        vm.deal(address(this),10  ether);
        vm.expectRevert(Donation.InvalidDonation.selector);
        address(donation).call{value: 0}("");
    }

    function testTransferOwnership() public{
        assertEq(donation.owner(),address(this));
        address newOwner = address(0x123);
        donation.transferOwnership(newOwner);
        assertEq(donation.owner(),newOwner);
    }
}
