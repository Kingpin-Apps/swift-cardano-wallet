# Quick start

Open a wallet, check balance, send ADA — the five-lines-of-code path.

## Overview

This article walks through the smallest useful program: open an HD wallet from a BIP-39
mnemonic, query its balance, and send 5 ADA to another address. We use Blockfrost as
the chain provider; `Koios` and `Ogmios` are drop-in replacements via ``ProviderConfig``.

## The five lines

```swift
import SwiftCardanoWallet

let wallet = try await Wallet.mnemonic(
    phrase: "abandon abandon abandon … about",
    network: .mainnet,
    provider: .koios(network: .mainnet)
)
let txId = try await wallet.send(
    lovelace: 5_000_000,
    to: try Address.fromBech32("addr1q…")
)
print(txId)
```

`Wallet` is an enum — the call above builds a ``MnemonicWallet`` and wraps it in
``Wallet/mnemonic(_:)``. The instance methods (``Wallet/balance()``, ``Wallet/utxos()``,
``Wallet/send(lovelace:to:)``) dispatch to the wrapped actor.

That's it — `send(lovelace:to:)` builds the transaction, signs it with the wallet's keys,
and submits via the chosen provider. The returned `String` is the on-chain transaction id.

## Step by step

If you want to inspect the transaction before submitting (typical for production code that
should show the fee to the user first), break the call apart:

### 1. Construct the wallet

```swift
let wallet = try await Wallet.mnemonic(
    phrase: phrase,                                     // 12 / 15 / 18 / 21 / 24 word BIP-39
    network: .mainnet,
    provider: .koios(network: .mainnet),
    accountIndex: 0,                                    // CIP-1852 account index
    gapLimit: 20                                        // BIP-44 standard
)
```

This builds an ``MnemonicWallet`` actor and wraps it in ``Wallet/mnemonic(_:)``.
Construction is `async` because it resolves the provider — for `Blockfrost`, that's an
HTTP capability check. No keys touch disk; the mnemonic is held in memory.

### 2. Read state

```swift
let address = try await wallet.primaryAddress()         // role 0, index 0 for mnemonic
let balance = try await wallet.balance()                // ADA + multi-asset + rewards
let utxos   = try await wallet.utxos()                  // tracker-cached snapshot
print("address: \(try address.toBech32())")
print("ada: \(balance.lovelace) (over \(balance.utxoCount) UTxOs)")
```

For mnemonic wallets, ``Wallet/balance()`` triggers an initial chain sweep across the
`external` and `change` roles up to `gapLimit`. Subsequent calls return the cached
snapshot until you explicitly call ``MnemonicWallet/refresh()`` (e.g. after a
successful submit — reachable via ``Wallet/mnemonicWallet``).

### 3. Build the transaction

`prepareSend` lives on the concrete actor, not the enum — drop down via the typed
accessor:

```swift
let dest = try Address.fromBech32("addr1q…")
let prepared = try await wallet.mnemonicWallet!.prepareSend(
    lovelace: 5_000_000,
    to: dest
)

print("fee: \(prepared.transaction.transactionBody.fee) lovelace")
print("signing paths: \(prepared.signingPaths.count)")
```

``PreparedTransaction`` holds the unsigned `Transaction`, the derivation paths required
to sign each input, the underlying chain context, and a reference to the wallet's
``KeyManager``. Coin selection has already run; the fee is final.

### 4. Sign

```swift
let signed = try await prepared.sign()
```

``PreparedTransaction/sign()`` walks each derivation path, asks the wallet's
``KeyManager`` for the matching signing key, signs the body hash, and assembles the vkey
witnesses. The result is a fully witnessed ``SignedTransaction``.

### 5. Submit

```swift
let txId = try await signed.submit()
print(txId)
```

`submit()` hands the CBOR-encoded transaction to the provider and returns the transaction
id reported by the backend.

If you want a fire-and-forget version, the original five-line snippet is just:

```swift
let txId = try await wallet.send(lovelace: 5_000_000, to: dest)
```

## Networks

| Network | Provider examples |
|---|---|
| `.mainnet` | `.koios(network: .mainnet)`, `.demeter(network: .mainnet)`, `.iagonInsight(network: .mainnet)`, `.nexus(network: .mainnet)` |
| `.preprod` | `.koios(network: .preprod)`, `.demeter(network: .preprod)`, `.iagonInsight(network: .preprod)`, `.nexus(network: .preprod)` |
| `.preview` | `.koios(network: .preview)`, `.demeter(network: .preview)`, `.nexus(network: .preview)` (Iagon Insight has no preview) |

Blockfrost.io is shutting down (preview 2026-12-15, preprod 2026-12-30, mainnet 2027-01-31), so `.blockfrost` is no longer listed. `.blockfrostCompatible(basePath:)` points at any other Blockfrost-compatible server.

For unit tests against a stub backend, use `provider: .custom(make: { ... })` and supply
your own ``SwiftCardanoChain/ChainContext`` implementation — see
`Tests/SwiftCardanoWalletTests/StubChainContext.swift` for the pattern.

## What's next

- <doc:WalletTypes> — CLI keys, encrypted blobs, watch-only (including address-only
  monitoring), multisig, hardware.
- ``Wallet/sendTo(handle:lovelace:)`` — resolve `$alice` → address via
  `swift-handles-api`, then send. Pass a ``DefaultHandleResolver`` to the wallet's
  `handleResolver:` init parameter.
- ``MnemonicWallet/registerStake()`` / ``MnemonicWallet/delegate(toPool:)`` /
  ``MnemonicWallet/claimAllRewards()`` — staking shortcuts (reachable via
  `wallet.mnemonicWallet`).
- ``MnemonicWallet/mintNFT(name:metadata:ttlSlotsFromNow:to:)`` — one-shot CIP-25 NFT
  minting under a generated native-script policy. CIP-25 v2 byte-keyed asset names are
  available via ``CIP25NFTMetadata/encode(policyId:assetName:version:)`` with
  `version: .v2`.
- ``MnemonicWallet/mint(amount:assetName:plutusPolicy:redeemer:to:minOutputLovelace:metadata:collateral:additionalSigningPaths:)`` —
  Plutus V1 / V2 / V3 minting. Auto-picks collateral; uses a Unit redeemer by default;
  TxBuilder auto-estimates execution units when the redeemer's `exUnits` is `nil`.
- ``MnemonicWallet/delegateVote(to:)`` / ``MnemonicWallet/vote(on:vote:anchor:)`` —
  Conway-era governance.

## Persistence

The five-line snippet keeps the mnemonic in memory only. For a real app, encrypt the
mnemonic with a user passphrase and persist the resulting blob. Use
``EncryptedKeyManager`` to encrypt and a ``KeyStore`` (``FileKeyStore`` for general use,
``KeychainKeyStore`` on Apple platforms) to store:

```swift
let encrypted = try await EncryptedKeyManager(
    mnemonic: phrase,
    passphrase: userPassphrase
)
let blob = try await encrypted.encryptedBlob(passphrase: userPassphrase)

let store = KeychainKeyStore(service: "com.example.MyWallet")
try await store.save(blob, id: "primary")
```

To re-open later, use the ``Wallet/encrypted(blob:passphrase:network:provider:accountIndex:utxoStore:gapLimit:handleResolver:)``
factory — it decrypts the blob and constructs the wallet in one call:

```swift
let blob = try await store.load(id: "primary")
let wallet = try await Wallet.encrypted(
    blob: blob,
    passphrase: userPassphrase,
    network: .mainnet,
    provider: .koios(network: .mainnet)
)
// `wallet.kind == .mnemonic` — encryption is a key-management concern, not a runtime one.
```
