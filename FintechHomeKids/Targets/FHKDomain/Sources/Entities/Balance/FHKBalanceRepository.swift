//
//  FHKBalanceRepository.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 15/9/26.
//

import Foundation
import FLibInjections
import FHKCore

// MARK: - Contract
public struct FHKBalanceRepository: Sendable {
    
    public var fetchBalance:
    @Sendable(UUID) async throws(FHKAppError) -> FHKBalanceEntity = { _ in
        throw FHKAppError.unknown
    }
    
    public var updateBalance:
    @Sendable(UUID, FHKUpdateBalanceParams) async throws(FHKAppError) -> FHKBalanceEntity = { _, _ in
        throw FHKAppError.unknown
    }
    
    public var sendGoldenTicket:
    @Sendable(FHKGoldenTicketParamsEntity) async throws(FHKAppError) -> Void = { _ in
        throw FHKAppError.unknown
    }
    
    public init () {}
}

// MARK: - KeyPath Access
public extension DependenciesInjection {
    
    var fhkBalanceRepository: FHKBalanceRepository {
        get { get(FHKBalanceRepository.self, preview: .preview, testing: .test) }
        set { set(newValue, for: FHKBalanceRepository.self) }
    }
}

// MARK: - Mocks & Previews
#if DEBUG
extension FHKBalanceRepository {
    
    static var test: Self {
        Self()
    }
    
    static var preview: Self {
        var preview = Self()
        
        preview.fetchBalance = { _ in
            FHKBalanceEntity.previewItem
        }
        
        preview.updateBalance = { _, _ in
            FHKBalanceEntity.previewItem
        }
        
        return preview
    }
}
#endif
