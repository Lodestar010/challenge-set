// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

/// Harbor title registry: collects small filing fees for the keeper.
contract KeeperRegistry {
    address public keeper;
    address public feeRecipient;
    uint256 public filings;

    constructor() {
        keeper = msg.sender;
        feeRecipient = msg.sender;
    }

    modifier onlyKeeper() {
        require(msg.sender == keeper, "not keeper");
        _;
    }

    function fileTitle() external payable {
        require(msg.value > 0, "fee required");
        filings += 1;
    }

    function setFeeRecipient(address next) external onlyKeeper {
        require(next != address(0), "zero recipient");
        feeRecipient = next;
    }

    function sweep() external onlyKeeper {
        uint256 amount = address(this).balance;
        (bool ok, ) = feeRecipient.call{value: amount}("");
        require(ok, "sweep failed");
    }
}
