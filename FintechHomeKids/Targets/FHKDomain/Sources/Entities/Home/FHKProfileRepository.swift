//
//  FHKProfileRepository.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 15/9/26.
//

import Foundation
import FLibInjections
import FHKCore

// MARK: - Contract
public struct FHKProfileRepository: Sendable {
    
    public var getLanguageCurrent:
    @Sendable() async -> String = { LanguageType.en.code }
    
    public var setNewLanguage:
    @Sendable @MainActor (String) async throws -> Void = { _ in }
    
    public var clearTokens:
    @Sendable() throws -> Void = { }
    
    public init() {}
}

// MARK: - KeyPath Access
public extension DependenciesInjection {
    
    var fhkProfileRepository: FHKProfileRepository {
        get { get(FHKProfileRepository.self, preview: .preview, testing: .test) }
        set { set(newValue, for: FHKProfileRepository.self) }
    }
}


// MARK: - Mocks & Previews
#if DEBUG
extension FHKProfileRepository {
    static var test: Self {
        Self()
    }
    
    static var preview: Self {
        var preview = Self()
        
        preview.getLanguageCurrent = {
            return LanguageType.en.code
        }
        
        preview.setNewLanguage = { _ in }
        
        preview.clearTokens = {}
        
        return preview
    }
}

#endif
