//
//  FHKSplashRepositoryTest.swift
//  fintechKids
//
//  Created by fleon  on 8/6/26.
//

import Testing
import FLibInjections
import FHKDomain
import Foundation
@testable import FHKAuth
internal import FHKCore
internal import FLibStorage
internal import FHKInfrastructure

@Suite("SplashRepository")
struct FHKSplashRepositoryTest {
    
    @Test("Return language previous selected and saved",
          .tags(.language))
    func readPreviewLanguageSelected_thenReturnLanguage() async throws {
        try await inject.withOverrides {
            inject.fhkStorage = FHKStorageManager.test
            
            let sut = FHKSplashRepository.live
            let language = try await sut.readLanguageCurrent()
            
            #expect(language == "EN")
        }
    }
    
    @Test("Return change language selected and saved",
          .tags(.language))
    func readSelectedLanguageSelected_thenReturnLanguage() async throws {

        try await inject.withOverrides {
            let splashSpy = CallTracker()
            var mockStorage = FHKStorageManager.test
            
            mockStorage.readUserDefaultsData = { _  in
                splashSpy.increment()
                return try? JSONEncoder().encode("ES")
            }
            
            inject.fhkStorage = mockStorage
            let sut = FHKSplashRepository.live
            let language = try await sut.readLanguageCurrent()
            
            #expect(language == "ES")
            #expect(splashSpy.isCalled)
            #expect(splashSpy.callCount == 1)
        }
    }
    
    @Test("Return nil if user not selected language previously",
          .tags(.language))
    func readUnselectedLanguage_thenReturnNil() async throws {
        let splashSpy = CallTracker()
        
        try await inject.withOverrides {
            var mockStorage = FHKStorageManager.test
            
            mockStorage.readUserDefaultsData = { _ in
                splashSpy.increment()
                return nil // We return whatever we want.
            }
            
            inject.fhkStorage = mockStorage
            let sut = FHKSplashRepository.live
            
            let language = try await sut.readLanguageCurrent()
            
            #expect(language == nil)
            #expect(splashSpy.isCalled)
            #expect(splashSpy.callCount == 1)
        }
    }
}
