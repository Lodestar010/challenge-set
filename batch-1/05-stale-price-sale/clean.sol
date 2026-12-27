// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

interface IPriceFeed {
    function latestRoundData() external view returns (
        uint80 roundId, int256 answer, uint256 startedAt, uint256 updatedAt, uint80 answeredInRound
    );
}

/// Sells harbor titles priced in USD, paid in ether at the feed price.
contract TitleSale {
    IPriceFeed public feed;
    uint256 public titlePriceUsd = 100e8; // $100, 8 decimals like the feed
    uint256 public maxStaleness = 1 hours;
    mapping(address => uint256) public titlesOf;

    constructor(IPriceFeed _feed) {
        feed = _feed;
    }

    function buyTitle() external payable {
        (uint80 roundId, int256 answer, , uint256 updatedAt, uint80 answeredInRound) = feed.latestRoundData();
        require(answer > 0, "bad price");
        require(answeredInRound >= roundId, "stale round");
        require(block.timestamp - updatedAt <= maxStaleness, "price too old");
        uint256 ethPriceUsd = uint256(answer);
        uint256 costWei = (titlePriceUsd * 1e18) / ethPriceUsd;
        require(msg.value >= costWei, "underpaid");
        titlesOf[msg.sender] += 1;
    }
}
