## 2.1.4 (2027-01-01)

### Fix

- **deps**: require swift-cardano-core 0.13.1, swift-cardano-utils 0.6.3, swift-cardano-cips 0.6.1, swift-cardano-chain 0.20.3, swift-cardano-txvalidator 0.7.3 and swift-cardano-txbuilder 2.0.9

## 2.1.3 (2026-12-31)

### Fix

- **deps**: require swift-cardano-chain 0.20.2 and resolve the latest packages

## 2.1.2 (2026-12-30)

## 2.1.1 (2026-12-23)

## 2.1.0 (2026-12-09)

### Feat

- add Demeter, Iagon Insight, Nexus and Blockfrost-compatible providers

### Fix

- require swift-cardano-chain 0.19.1

## 2.0.11 (2026-11-18)

### Fix

- require swift-cardano-chain 0.17.1 and txvalidator 0.6.5

## 2.0.10 (2026-11-08)

## 2.0.9 (2026-11-08)

## 2.0.8 (2026-11-08)

## 2.0.7 (2026-11-08)

## 2.0.6 (2026-11-07)

## 2.0.5 (2026-11-07)

### Fix

- scope balances to the account and follow the address gap rule
- refuse a Plutus mint whose collateral has no total_collateral
- verify multisig partial signatures and stop combine from trapping
- reject malformed cborHex and mismatched extended key pairs on import
- send to a handle only at a key-hash address on the wallet network
- reject out-of-range tip slots when minting an NFT

## 2.0.4 (2026-11-07)

## 2.0.3 (2026-11-07)

### Fix

- build extended signing keys with the throwing initializer

## 2.0.2 (2026-11-06)

### Fix

- correct the Hardware trait description

## 2.0.1 (2026-11-06)

## 2.0.0 (2026-10-30)

### Feat

- build against swift-cardano-core 0.10 with exact balances and ledger-valid CIP-25 metadata

## 1.7.2 (2026-09-24)

### Fix

- **keys**: zeroize on musl by guarding explicit_bzero with canImport(Musl)

## 1.7.1 (2026-07-09)

### Fix

- **keys**: make DRep key methods explicit per-conformer (no default impl)

## 1.7.0 (2026-07-09)

### Feat

- **governance**: dedicated CIP-0105 DRep keys (role 3)

## 1.6.0 (2026-07-09)

### Feat

- **send**: add prepareConsolidation (spend-all-to-self)

## 1.5.0 (2026-07-09)

### Feat

- **send**: prepareTransaction coin control (inputs: param)

## 1.4.0 (2026-07-09)

### Feat

- **send**: add prepareTransaction composable primitive

## 1.3.0 (2026-07-08)

### Feat

- **keys**: add SecretBox generic seal/open + TextEnvelopeKeyManager.parseSkey

## 1.2.0 (2026-07-08)

### Feat

- gate hardware-wallet path behind Hardware trait; drop unused GnuPG dep; declare iOS 18

## 1.1.2 (2026-06-11)

### Fix

- Linux build and test compatibility

## 1.1.1 (2026-05-31)

### Fix

- update SwiftCardanoCIPS

## 1.1.0 (2026-05-29)

### Feat

- **wallet**: add generate() factories + reorg tests

## 1.0.0 (2026-05-29)

### Feat

- widen money types and balance fields to Int64 for core 0.4.x

## 0.1.2 (2026-05-16)

### Fix

- use new secure CIP30 and add docs
- update packages to latests

## 0.1.1 (2026-05-10)

### Fix

- add more code and cleanup some unused
