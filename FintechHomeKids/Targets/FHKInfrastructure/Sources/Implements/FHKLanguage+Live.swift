//
//  FHKLanguage+Live.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 27/8/26.
//

import SwiftUI
import Observation
import FLibInjections
import FLibStorage
import FHKDomain
import FHKCore

public extension FHKLanguage {
    
    /// Implementación de producción (.live)
    @MainActor
    static var live: Self {
        let state = LanguageLiveState.shared
        var instance = FHKLanguage()
        
        instance.selectedLanguage = {
            state.selectedLanguage
        }
        
        instance.setSelectedLanguage = { newLanguage in
            state.selectedLanguage = newLanguage
        }
        
        instance.currentBundle = {
            state.currentBundle
        }
        
        instance.changeLanguage = { language in
            try await state.changeLanguage(to: language)
        }
        
        instance.languageTypeFromCode = { code in
            state.languageTypeFromCode(code)
        }
        
        return instance
    }
}

@Observable
@MainActor
private final class LanguageLiveState {
    var selectedLanguage: String = LanguageType.es.code
    var currentBundle: Bundle = .main
    
    private var storageManager: FHKStorageManager {
        inject.fhkStorage
    }
    
    // Instancia única compartida para la vida de la app
    static let shared = LanguageLiveState()
    
    private init() {
        Task { @MainActor in
            do {
                try await self.loadLanguageSync()
            } catch {
                let fallback = LanguageType.es.code
                self.selectedLanguage = fallback
                self.updateBundle(for: fallback)
            }
        } 
    }
    
    func changeLanguage(to language: String) async throws {
        updateBundle(for: language)
        selectedLanguage = language
        try await storageManager.saveUserDefaults(language, forKey: UserDefaultsKeys.languageKey)
    }
    
    func languageTypeFromCode(_ string: String) -> LanguageType {
        LanguageType(rawValue: string) ?? .es
    }
    
    private func loadLanguageSync() async throws {
        let savedLanguage = try await storageManager.readUserDefaults(
            String.self,
            forKey: UserDefaultsKeys.languageKey
        )
        
        let langCode = savedLanguage ?? LanguageType.es.code
        self.selectedLanguage = langCode
        self.updateBundle(for: langCode)
        
    }
    
    private func updateBundle(for language: String) {
        if let path = Bundle.main.path(forResource: language, ofType: "lproj"),
           let bundle = Bundle(path: path) {
            self.currentBundle = bundle
        } else {
            self.currentBundle = .main
        }
    }
}
