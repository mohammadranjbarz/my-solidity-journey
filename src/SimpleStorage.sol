pragma solidity ^0.8.13;

contract SimpleStorage{
    uint256 number;

    function store (uint256 _number) public {
        number = _number ;
    }

    function retrieve() public view returns(uint256) {
        return number;
    }

    function increment() public{
        number ++;
    }
}