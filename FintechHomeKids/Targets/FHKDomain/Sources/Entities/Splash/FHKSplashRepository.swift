//
//  FHKSplashRepository.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 25/8/26.
//

import Foundation
import FLibInjections
import FHKCore

public struct FHKSplashRepository: Sendable {
    public var loadSetting: @Sendable () async throws(FHKAppError) -> FHKRemoteConfigEntity = { throw  FHKAppError.unknown }
    public var readLanguageCurrent: @Sendable () async throws(FHKAppError) -> String? = { nil }
    public var checkVersion: @Sendable (_ params: FHKAppVersionParams) async throws(FHKAppError) -> FHKAppVersionEntity? = { _ in throw FHKAppError.unknown
    }
    
    public init() {}
}

public extension DependenciesInjection {
    var fhkSplashRepository: FHKSplashRepository {
        get { get(FHKSplashRepository.self, preview: .preview, testing: .test) }
        set { set(newValue, for: FHKSplashRepository.self) }
    }
}

#if DEBUG
public extension FHKSplashRepository {
    
    static var test: Self {
        var repository = Self()
        
        repository.loadSetting = {
            FHKRemoteConfigEntity(cachedTimeExpiration: 1,
                                  enabledLanguages: ["en" : true],
                                  menusBottomBarEnables: [FHKMenuHomeItem.previewMenuHomeItem],
                                  updatedAt: "2026-11-28T05:49:06.791Z")
        }
        
        repository.readLanguageCurrent = { "es" }
        
        repository.checkVersion = { _ in
            FHKAppVersionEntity(platform: "IOS",
                                currentVersion: "1.0.0",
                                latestVersion: "1.2.0",
                                minRequiredVersion: "1.0.0",
                                isUpToDate: false,
                                updateAvailable: true,
                                forceUpdate: false,
                                storeUrl: "https://apps.apple.com/app/id000000000",
                                releaseNotes: "Performance improvements and new security features.",
                                message: "A new version (1.2.0) is available in the store.")
        }
        
        return repository
    }
    
    static var preview: Self {
        var repository = Self()
        
        repository.readLanguageCurrent = { "en" }
        
        repository.checkVersion = { _ in
            FHKAppVersionEntity(platform: "IOS",
                                currentVersion: "1.0.0",
                                latestVersion: "1.2.0",
                                minRequiredVersion: "1.0.0",
                                isUpToDate: false,
                                updateAvailable: true,
                                forceUpdate: false,
                                storeUrl: "https://apps.apple.com/app/id000000000",
                                releaseNotes: "Performance improvements and new security features.",
                                message: "A new version (1.2.0) is available in the store.")
        }
        
        return repository
    }
}

#endif
