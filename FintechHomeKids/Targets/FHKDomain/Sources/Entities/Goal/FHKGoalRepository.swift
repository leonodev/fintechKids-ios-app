//
//  FHKGoalRepository.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 6/9/26.
//

import Foundation
import FLibInjections

// MARK: - Contract
public struct FHKGoalRepository: Sendable {
    
    public var createGoal: @Sendable
    (FHKGoalMemberEntity) async throws -> Void = { _ in }
    
    public var getGoals: @Sendable
    (Bool) async throws -> [FHKGoalEntity] = { _ in [] }
    
    
    
    
    public var createGoalMember: @Sendable
    (FHKGoalEntity) async throws -> Void = { _ in }
    
    public var fetchGoalMember: @Sendable
    (UUID, Bool) async throws -> [FHKGoalEntity] = { _, _ in [] }
    
    public var fetchGoalMemberFamily: @Sendable
    (Bool) async throws -> [FHKGoalEntity] = { _ in [] }
    
    public var clearCache: @Sendable
    () async -> Void = { }
    
    public init() {}
}

// MARK: - KeyPath Access
public extension DependenciesInjection {
    
    var fhkGoalsRepository: FHKGoalRepository {
        get { get(FHKGoalRepository.self, preview: .preview(2), testing: .test) }
        set { set(newValue, for: FHKGoalRepository.self) }
    }
}

// MARK: - Mocks & Previews
#if DEBUG
extension FHKGoalRepository {
    
    static var test: Self {
        Self()
    }
    
    static func preview(_ count: Int) -> Self {
        var repository = Self()
        
        repository.clearCache = {}
        
        repository.getGoals = { _ in
            FHKGoalEntity.previewItem(count)
        }
        
        repository.createGoalMember = { _ in }
        
        repository.fetchGoalMember = { memberId, isForceRefresh in
            FHKGoalEntity.previewItem(count)
        }
        
        repository.fetchGoalMemberFamily = { isForceRefresh in
            FHKGoalEntity.previewItem(count)
        }
        
        repository.clearCache = {}
        
        return repository
    }
}

public extension FHKGoalEntity {
    static func previewItem(_ count: Int) -> [Self] {
        var previewItems = [FHKGoalEntity]()
        
        for _ in 1...count {
            let item = FHKGoalEntity.previewItem
            
            previewItems.append(item)
        }
        return previewItems
    }
}

#endif
