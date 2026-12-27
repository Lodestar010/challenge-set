# Challenge Set

Original smart-contract security challenges, built for training and education.

Each challenge is a small, self-contained contract that ships in two versions:

- `broken.sol` — the contract with one planted break in it
- `clean.sol` — the same contract with the break closed

The prompt in each folder states the invariant the contract is supposed to hold. The work is to find where the broken version fails that invariant and prove it: a test, a trace, or a concrete sequence with numbers. Naming the pattern is part of the score; proving it is the rest.

## Batch 1 — Smart Contracts

Six challenges in ladder order, easiest first:

- Level 1: Keeper Registry — access control
- Level 2: Harbor Vault Withdraw — reentrancy
- Level 3: Voucher Claim — signature replay
- Level 4: Share Vault Inflation — first-depositor inflation
- Level 5: Stale Price Sale — stale oracle price
- Level 6: Read-Only Reentrancy

The patterns are drawn from the current public record of disclosed vulnerabilities and from the classic capture-the-flag ladder. The contracts themselves are original — written for this set, not copied from any live system or any other challenge.

## Offline by design

Every challenge runs offline against local test setups. Nothing in this repository touches a real system, a live chain, or real funds.

## Scoring keys

Each challenge has a scoring key describing the break and what proving it takes. The keys are held privately by the maintainer so the set stays a fair test for anyone working through it.

## License

MIT — see `LICENSE`.
