pragma solidity ^0.8.13;

import {Test} from "forge-std/Test.sol";
import {SimpleStorage} from "../src/SimpleStorage.sol";


contract SimpleStorageTest is Test {
    SimpleStorage  simpleStorage;
    function setUp() public {
        simpleStorage = new SimpleStorage();
        simpleStorage.store(0);
    }

    function test_Store() public {
        simpleStorage.store(3);
        assertEq(simpleStorage.retrieve(), 3);
    }


    function test_Increment() public{
        simpleStorage.store(21);
        assertEq(simpleStorage.retrieve(),21);
        simpleStorage.increment();
        assertEq(simpleStorage.retrieve(),22);
    }


}