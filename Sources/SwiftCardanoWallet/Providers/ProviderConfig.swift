import Foundation
import SwiftCardanoCore
import SwiftCardanoChain
import SystemPackage

/// Declarative configuration for a chain backend. Resolved into a concrete
/// `any ChainContext` by ``ProviderFactory``.
public enum ProviderConfig: @unchecked Sendable {
    /// Offline JSON transfer file (built on an online machine, ferried via USB).
    case offline(filePath: String, network: Network = .mainnet)

    /// Blockfrost. `projectId` is your `mainnet…` / `preprod…` / `preview…` API key.
    /// Pass `nil` to read it from the `BLOCKFROST_PROJECT_ID` environment variable.
    ///
    /// - Important: Blockfrost.io is shutting down (preview 2026-12-15, preprod 2026-12-30,
    ///   mainnet 2027-01-31). Use ``koios(network:apiKey:)``, ``demeter(apiKey:network:)``,
    ///   ``iagonInsight(apiKey:network:)`` or ``nexus(apiKey:network:)`` instead.
    case blockfrost(projectId: String? = nil, network: Network = .mainnet)

    /// Any Blockfrost-compatible server at `basePath`, such as a self-hosted Dolos or
    /// Yaci Store. `projectId` is optional; with none, no key header is sent.
    case blockfrostCompatible(basePath: String, projectId: String? = nil, network: Network = .mainnet)

    /// Demeter's Blockfrost-compatible API. Pass `nil` to read `DEMETER_API_KEY`.
    case demeter(apiKey: String? = nil, network: Network = .mainnet)

    /// Iagon Insight's Blockfrost-compatible API (mainnet and preprod only).
    /// Pass `nil` to read `IAGON_API_KEY`.
    case iagonInsight(apiKey: String? = nil, network: Network = .mainnet)

    /// GeroWallet Nexus. Pass `nil` to read `NEXUS_API_KEY`.
    case nexus(apiKey: String? = nil, network: Network = .mainnet)

    /// Koios. `apiKey` is optional (Koios is publicly accessible without one for low-volume use).
    case koios(network: Network = .mainnet, apiKey: String? = nil)

    /// Power-user escape hatch: bring your own ChainContext (Ogmios, Kupo, NodeSocket, mock).
    /// The closure runs once during ``Wallet`` construction.
    case custom(make: @Sendable () async throws -> any ChainContext)

    /// The network this provider is targeting — useful for sanity-checking against the wallet's
    /// configured network without spinning up a connection.
    public var network: Network {
        switch self {
        case .offline(_, let network),
             .blockfrost(_, let network),
             .blockfrostCompatible(_, _, let network),
             .demeter(_, let network),
             .iagonInsight(_, let network),
             .nexus(_, let network),
             .koios(let network, _):
            return network
        case .custom:
            // For custom contexts we trust the caller. Network conflicts (if any)
            // are detected at runtime when the wallet first queries protocol params.
            return .mainnet
        }
    }
}
