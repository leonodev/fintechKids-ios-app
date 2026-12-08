//
//  FHKRewardRepository.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 21/9/26.
//

import Foundation
import FLibInjections
import FHKCore

// MARK: - Contract
public struct FHKRewardRepository: Sendable {
    
    public var createParentReward:
    @Sendable(FHKRewardParentParams) async throws(FHKAppError) -> FHKRewardParentEntity = { _ in
        throw FHKAppError.unknown
    }
    
    public var fetchParentRewards:
    @Sendable(Bool) async throws(FHKAppError) -> [FHKRewardParentEntity] = { _ in
        throw FHKAppError.unknown
    }
    
    public var changeMemberReward:
    @Sendable(FHKRewardChangeParams) async throws(FHKAppError) -> FHKRewardChangeEntity = { _ in
        throw FHKAppError.unknown
    }
    
    public var clearCache: @Sendable() async -> Void = { }
    
    public init() {}
}

// MARK: - KeyPath Access
public extension DependenciesInjection {
    
    var fhkRewardRepository: FHKRewardRepository {
        get { get(FHKRewardRepository.self, preview: .preview, testing: .test) }
        set { set(newValue, for: FHKRewardRepository.self) }
    }
}

// MARK: - Mocks & Previews
#if DEBUG
extension FHKRewardRepository {
    static var test: Self {
        Self()
    }
    
    static var preview: Self {
        var preview = Self()
        
        preview.createParentReward = { _ in
            FHKRewardParentEntity.previewItem
        }
        
        preview.fetchParentRewards = { _ in
            FHKRewardParentEntity.previewItem(2)
        }
        
        preview.changeMemberReward = { _ in
            FHKRewardChangeEntity.previewItem
        }
        
        preview.clearCache = { }
        
        return preview
    }
}
#endif
