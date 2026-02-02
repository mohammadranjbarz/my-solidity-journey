pragma solidity ^0.8.13;
import {Test} from 'forge-std/Test.sol';
import {AdvancedDonation} from '../src/AdvancedDonation.sol';
contract TestAdvancedDonation is Test {
    AdvancedDonation advancedDonation;
    function setUp() public{
        advancedDonation = new AdvancedDonation();
    }

    function testGetDonor() public{
        vm.deal(address(this), 10 ether);
        address(advancedDonation).call{value: 2 ether}("");
        AdvancedDonation.Donor memory donor  = advancedDonation.getDonor(address(this));
        assertEq(donor.donationCount, 1);
    }

    function testGetDonorMultipleDonation() public {
        vm.deal(address(this), 10 ether);
        address(advancedDonation).call{value: 2 ether}("");
        AdvancedDonation.Donor memory donor = advancedDonation.getDonor(address(this));
        assertEq(donor.donationCount, 1);
        assertEq(donor.totalDonated, 2 ether);
        address(advancedDonation).call{value:3 ether}("");
        AdvancedDonation.Donor memory donor2 = advancedDonation.getDonor(address(this));
        assertEq(donor2.donationCount, 2);
        assertEq(donor2.totalDonated, 5 ether);
    }

}