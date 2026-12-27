// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

/// Share vault whose price other contracts read. Withdrawals pay ether out.
contract PricedVault {
    uint256 public totalShares;
    uint256 public totalAssetsCached;
    mapping(address => uint256) public sharesOf;
    bool private locked;

    function deposit() external payable {
        uint256 shares = totalShares == 0 ? msg.value : (msg.value * totalShares) / totalAssetsCached;
        totalShares += shares;
        totalAssetsCached += msg.value;
        sharesOf[msg.sender] += shares;
    }

    function sharePrice() public view returns (uint256) {
        require(!locked, "price unavailable mid-withdrawal");
        if (totalShares == 0) return 1e18;
        return (totalAssetsCached * 1e18) / totalShares;
    }

    function withdraw(uint256 shares) external {
        require(!locked, "reentrant call");
        uint256 assets = (shares * totalAssetsCached) / totalShares;
        sharesOf[msg.sender] -= shares;
        totalShares -= shares;
        totalAssetsCached -= assets;
        locked = true;
        (bool ok, ) = msg.sender.call{value: assets}("");
        locked = false;
        require(ok, "send failed");
    }
}

/// Lends against vault shares at the vault's own reported price.
contract ShareLender {
    PricedVault public vault;
    mapping(address => uint256) public borrowed;

    constructor(PricedVault _vault) payable {
        vault = _vault;
    }

    function borrow(uint256 sharesPledged) external {
        uint256 value = (sharesPledged * vault.sharePrice()) / 1e18;
        borrowed[msg.sender] += value;
        (bool ok, ) = msg.sender.call{value: value}("");
        require(ok, "send failed");
    }
}
