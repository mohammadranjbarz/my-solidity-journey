pragma solidity ^0.8.13;

contract Donation {
    mapping(address => uint256) public donations;

    function getDonation(address _donor) public view returns(uint256){
        return donations[_donor];
    }

    receive() external payable {
        donations[msg.sender] += msg.value;
    }

    
}