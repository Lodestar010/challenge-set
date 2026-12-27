// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

/// Pays a fixed grant against a voucher signed by the harbor office.
contract VoucherClaim {
    address public office;
    uint256 public grant = 1 ether;

    constructor() payable {
        office = msg.sender;
    }

    function claim(address beneficiary, bytes calldata signature) external {
        bytes32 digest = keccak256(abi.encodePacked(beneficiary, grant));
        bytes32 ethDigest = keccak256(abi.encodePacked("\x19Ethereum Signed Message:\n32", digest));
        require(recover(ethDigest, signature) == office, "bad voucher");
        (bool ok, ) = beneficiary.call{value: grant}("");
        require(ok, "pay failed");
    }

    function recover(bytes32 digest, bytes calldata sig) internal pure returns (address) {
        require(sig.length == 65, "bad sig length");
        bytes32 r; bytes32 s; uint8 v;
        assembly {
            r := calldataload(sig.offset)
            s := calldataload(add(sig.offset, 32))
            v := byte(0, calldataload(add(sig.offset, 64)))
        }
        return ecrecover(digest, v, r, s);
    }
}
