pragma solidity ^0.8.3;

import {Test, console} from "forge-std/Test.sol";
import {Donation} from "../src/Donation.sol";

contract DonationTest is Test {
    Donation donation;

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
}
