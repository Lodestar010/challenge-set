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
    mapping(address => uint256) public titlesOf;

    constructor(IPriceFeed _feed) {
        feed = _feed;
    }

    function buyTitle() external payable {
        (, int256 answer, , , ) = feed.latestRoundData();
        uint256 ethPriceUsd = uint256(answer);
        uint256 costWei = (titlePriceUsd * 1e18) / ethPriceUsd;
        require(msg.value >= costWei, "underpaid");
        titlesOf[msg.sender] += 1;
    }
}
