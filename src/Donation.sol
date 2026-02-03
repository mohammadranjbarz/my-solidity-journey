pragma solidity ^0.8.13;
 
contract Donation {
    mapping(address => uint256) public donations;
    address public owner;

    // Events
    event  DonationReceived(address indexed donor, uint256 amount);
    event  Withdrawn(address indexed owner, uint256 amount);

    error NotOwner();
    error InsufficientBalance();
    error InvalidDonation();


    address [] donors;

    constructor(){
        owner = msg.sender;
    }


    receive() external payable validDonation{
        donations[msg.sender] += msg.value;
        emit DonationReceived(msg.sender, msg.value);
        addDonor(msg.sender);
    }

    modifier onlyOwner(){
        if(msg.sender != owner) revert NotOwner();
        _;
    }

    modifier validDonation(){
        if(msg.value == 0) revert InvalidDonation();
        _;
        
    }

    function isDonor(address _address) internal view returns (bool){
        for (uint256 i = 0; i< donors.length ; i++){
            if(donors[i] == _address){
                return true;
            }
        }
        return false;
    }

    function getDonors() public view returns(address [] memory){
        return donors;
    }

    function addDonor (address _address) internal{
        if (!isDonor(_address)){
            donors.push(_address);
        }
    }

    function getDonation(address _donor) public view returns(uint256){
        return donations[_donor];
    }

    function withdraw() public onlyOwner {
        uint256 balance = address(this).balance;
        payable(owner).transfer(address(this).balance);
        emit Withdrawn(owner, balance);
    }

}