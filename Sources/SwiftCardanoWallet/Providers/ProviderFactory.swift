import Foundation
import SwiftCardanoCore
import SwiftCardanoChain
import SystemPackage

public enum ProviderFactory {
    /// Materialize a ``ProviderConfig`` into a live ``ChainContext``.
    public static func make(_ config: ProviderConfig) async throws -> any ChainContext {
        switch config {
        case .offline(let path, let network):
            return try OfflineTransferChainContext(
                filePath: FilePath(path),
                network: network
            )

        case .blockfrost(let projectId, let network):
            return try await BlockFrostChainContext(
                projectId: projectId,
                network: network,
                environmentVariable: "BLOCKFROST_PROJECT_ID"
            )

        case .blockfrostCompatible(let basePath, let projectId, let network):
            return try await BlockFrostChainContext(
                projectId: projectId,
                network: network,
                basePath: basePath
            )

        case .demeter(let apiKey, let network):
            return try await DemeterChainContext(apiKey: apiKey, network: network)

        case .iagonInsight(let apiKey, let network):
            return try await IagonInsightChainContext(apiKey: apiKey, network: network)

        case .nexus(let apiKey, let network):
            return try await NexusChainContext(apiKey: apiKey, network: network)

        case .koios(let network, let apiKey):
            return try await KoiosChainContext(
                apiKey: apiKey,
                network: network
            )

        case .custom(let make):
            return try await make()
        }
    }
}
