// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

/// Simple ether vault for harbor dues.
contract HarborVault {
    mapping(address => uint256) public balances;
    bool private locked;

    function deposit() external payable {
        balances[msg.sender] += msg.value;
    }

    function withdraw() external {
        require(!locked, "reentrant call");
        uint256 amount = balances[msg.sender];
        require(amount > 0, "nothing to withdraw");
        balances[msg.sender] = 0;
        locked = true;
        (bool ok, ) = msg.sender.call{value: amount}("");
        locked = false;
        require(ok, "send failed");
    }
}
