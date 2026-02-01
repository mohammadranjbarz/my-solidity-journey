pragma solidity ^0.8.13;
 
contract Donation {
    mapping(address => uint256) public donations;
    address public owner;

    // Events
    event  DonationReceived(address indexed donor, uint256 amount);
    event  Withdrawn(address indexed owner, uint256 amount);


    constructor(){
        owner = msg.sender;
    }


    receive() external payable {
        donations[msg.sender] += msg.value;
        emit DonationReceived(msg.sender, msg.value);
    }

    function getDonation(address _donor) public view returns(uint256){
        return donations[_donor];
    }

    function withdraw() public {
        require(msg.sender == owner, 'You are not the owner');
        uint256 balance = address(this).balance;
        payable(owner).transfer(address(this).balance);
        emit Withdrawn(owner, balance);
    }

}