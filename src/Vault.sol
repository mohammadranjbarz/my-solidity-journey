pragma solidity ^0.8.3;
import {console} from "forge-std/Test.sol";

contract Vault {
    address owner;
    mapping(address => uint256) stakedAmounts;
    mapping(address => uint256) public  userShares;
    uint256 public totalShares;
    error WithdrawFailed();

    constructor(){
        owner = msg.sender;
    }
    
    receive() external payable {}

    modifier checkBalance() {
        require(address(this).balance > 0, "Vault is empty");
        _;
    }

    modifier checkUserShareBalance(uint256 sharedAmount) {
        console.log("checkUserShareBalance", sharedAmount);
        console.log("checkUserShareBalance", userShares[msg.sender]);
        require(userShares[msg.sender] >= sharedAmount, "Not enough shares");
        _;
    }

    function deposit() payable public {
        stakedAmounts[msg.sender] += msg.value;
        userShares[msg.sender] += msg.value;
        totalShares += msg.value;
    }

    function withdraw(uint256 sharedAmount) public checkUserShareBalance(sharedAmount) checkBalance {
        uint256 amountToWithdraw = (sharedAmount * address(this).balance) / totalShares;
        userShares[msg.sender] -= sharedAmount;
        stakedAmounts[msg.sender] -= amountToWithdraw;
        totalShares -= sharedAmount;
        console.log("withdraw amount to withdraw", amountToWithdraw);
        console.log("withdraw vault balance", address(this).balance);
        (bool success, ) = msg.sender.call{value: amountToWithdraw}("");
        if(!success) revert WithdrawFailed();
    }

    function shares(address user) public view returns (uint256) {
        return userShares[user];
    }
    
    
}