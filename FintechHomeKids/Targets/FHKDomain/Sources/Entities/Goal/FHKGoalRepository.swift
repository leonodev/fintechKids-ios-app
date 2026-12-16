//
//  FHKGoalRepository.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 6/9/26.
//

import Foundation
import FLibInjections
import FHKCore

// MARK: - Contract
public struct FHKGoalRepository: Sendable {
    
    // Parents
    public var createParentGoal: @Sendable
    (FHKGoalParentParams) async throws(FHKAppError) -> FHKGoalParentEntity = { _ in
        throw FHKAppError.unknown
    }
    
    public var fetchParentGoals: @Sendable
    (Bool) async throws(FHKAppError) -> [FHKGoalParentEntity] = { _ in
        throw FHKAppError.unknown
    }
    
    // Members
    public var createMemberGoal: @Sendable
    (FHKGoalMemberParams) async throws(FHKAppError) -> FHKGoalMemberEntity = { _ in
        throw FHKAppError.unknown
    }
    
    public var updateMemberGoal: @Sendable
    (Int, FHKUpdateGoalMemberParams) async throws(FHKAppError) -> FHKGoalMemberEntity = { _, _ in
        throw FHKAppError.unknown
    }
    
    public var fetchMemberGoals: @Sendable
    (Bool) async throws(FHKAppError) -> [FHKGoalMemberEntity] = { _ in
        throw FHKAppError.unknown
    }
    
    public var fetchUniqueMemberGoal: @Sendable
    (UUID, Bool) async throws(FHKAppError) -> [FHKGoalMemberEntity] = { _, _ in
        throw FHKAppError.unknown
    }
    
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
        
        repository.createParentGoal = { _ in
            FHKGoalParentEntity.previewItem
        }
        
        repository.fetchParentGoals = { _ in
            [FHKGoalParentEntity.previewItem]
        }
        
        repository.fetchMemberGoals = { _ in
            [FHKGoalMemberEntity.previewItem]
        }
        
        repository.fetchUniqueMemberGoal = { _, _ in
            [FHKGoalMemberEntity.previewItem]
        }
        
        repository.createMemberGoal = { _ in
            FHKGoalMemberEntity.previewItem
        }
        
        repository.updateMemberGoal = { _, _ in
            FHKGoalMemberEntity.previewItem
        }
        
        repository.clearCache = {}
        
        
//        repository.fetchGoalMember = { memberId, isForceRefresh in
//            FHKGoalEntity.previewItem(count)
//        }
//        

        repository.clearCache = {}
        
        return repository
    }
}

//public extension FHKGoalEntity {
//    static func previewItem(_ count: Int) -> [Self] {
//        var previewItems = [FHKGoalEntity]()
//        
//        for _ in 1...count {
//            let item = FHKGoalEntity.previewItem
//            
//            previewItems.append(item)
//        }
//        return previewItems
//    }
//}

#endif
