// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

/// Pays a fixed grant against a voucher signed by the harbor office.
contract VoucherClaim {
    address public office;
    uint256 public grant = 1 ether;
    mapping(address => uint256) public nonces;
    bytes32 public immutable domainSeparator;

    constructor() payable {
        office = msg.sender;
        domainSeparator = keccak256(abi.encode(block.chainid, address(this)));
    }

    function claim(address beneficiary, uint256 deadline, bytes calldata signature) external {
        require(block.timestamp <= deadline, "voucher expired");
        uint256 nonce = nonces[beneficiary];
        bytes32 digest = keccak256(abi.encode(domainSeparator, beneficiary, grant, nonce, deadline));
        bytes32 ethDigest = keccak256(abi.encodePacked("\x19Ethereum Signed Message:\n32", digest));
        require(recover(ethDigest, signature) == office, "bad voucher");
        nonces[beneficiary] = nonce + 1;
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
        require(uint256(s) <= 0x7FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF5D576E7357A4501DDFE92F46681B20A0, "malleable sig");
        return ecrecover(digest, v, r, s);
    }
}
