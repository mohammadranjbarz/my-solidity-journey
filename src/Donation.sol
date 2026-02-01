pragma solidity ^0.8.13;

contract Donation {
    mapping(address => uint256) public donations;
    address public owner;

    constructor(){
        owner = msg.sender;
    }


    receive() external payable {
        donations[msg.sender] += msg.value;
    }

    function getDonation(address _donor) public view returns(uint256){
        return donations[_donor];
    }

    function withdraw() public {
        require(msg.sender == owner, 'You are not the owner');
        payable(owner).transfer(address(this).balance);
    }

}