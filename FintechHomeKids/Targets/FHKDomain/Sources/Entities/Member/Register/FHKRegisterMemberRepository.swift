//
//  FHKRegisterMemberRepository.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 16/9/26.
//

import FLibInjections
import FHKCore

// MARK: - Contract
public struct FHKRegisterMemberRepository: Sendable {
    
    public var registerMembers: @Sendable(_ memberParams: [FHKRegisterMemberParams]) async throws(FHKAppError) -> [FHKRegistersMemberEntity] = { _ in throw FHKAppError .unknown}
    
    public init() {}
}

// MARK: - KeyPath Access
public extension DependenciesInjection {
    
    var fhkRegisterMembersRepository: FHKRegisterMemberRepository {
        get { get(FHKRegisterMemberRepository.self, preview: .preview, testing: .test) }
        set { set(newValue, for: FHKRegisterMemberRepository.self) }
    }
}

// MARK: - Mocks & Previews
#if DEBUG
extension FHKRegisterMemberRepository {
    static var test: Self {
        Self()
    }
    
    static var preview: Self {
        var preview = Self()
        
        preview.registerMembers = { _ in
            [FHKRegistersMemberEntity.previewItem]
        }
        
        return preview
    }
    
}

#endif

