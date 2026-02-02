pragma solidity ^0.8.3;

contract AdvancedDonation {
    address owner;

     struct Donor {
        uint256 totalDonated;
        uint256 lastDonatedTime;
        uint256 donationCount;
        string nickname;
    }

    mapping(address => Donor) public donorInfo;
    mapping(address => bool) hasDonated;

    constructor(){
        owner = msg.sender;
    }

    receive () external payable {
        donorInfo[msg.sender].totalDonated += msg.value;
        donorInfo[msg.sender].donationCount += 1;
        donorInfo[msg.sender].lastDonatedTime = block.timestamp;

        hasDonated[msg.sender] = true;
    }

    function getDonor(address _address) public view returns(Donor memory){
        return donorInfo[_address];
    }

}