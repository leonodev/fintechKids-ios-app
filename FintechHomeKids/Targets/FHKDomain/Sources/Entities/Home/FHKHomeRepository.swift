//
//  FHKHomeRepository.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 6/9/26.
//

import Foundation
import FLibInjections
import FHKCore

// MARK: - Contract
public struct FHKHomeRepository: Sendable {
    
    public var fetchMembers:
    @Sendable(Bool) async throws(FHKAppError) -> [FHKRegistersMemberEntity] = { _ in
        throw FHKAppError.unknown
    }
    
    public var fetchRewardCollected:
    @Sendable(Bool) async throws(FHKAppError) -> [FHKRewardCollectedEntity] = { _ in
        throw FHKAppError.unknown
    }
    
    public var fetchMemberById:
    @Sendable (_ memberId: UUID) async throws(FHKAppError) -> FHKRegistersMemberEntity? = { _ in
        throw FHKAppError.unknown
    }
    
    public init() {}
}

// MARK: - KeyPath Access
public extension DependenciesInjection {
    
    var fhkHomeRepository: FHKHomeRepository {
        get { get(FHKHomeRepository.self, preview: .preview, testing: .test) }
        set { set(newValue, for: FHKHomeRepository.self) }
    } 
}

// MARK: - Mocks & Previews
#if DEBUG
extension FHKHomeRepository {
    static var test: Self {
        Self()
    }
    
    static var preview: Self {
        var preview = Self()
        
        preview.fetchMembers = { _ in
            [FHKRegistersMemberEntity.previewItem]
        }
        
        preview.fetchRewardCollected = { _ in
            FHKRewardCollectedEntity.previewItem(2)
        }
        
        preview.fetchMemberById = { _ in
            FHKRegistersMemberEntity.previewItem
        }
        
        return preview
    }
}

#endif
