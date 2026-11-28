//
//  FHKSplashRepository.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 27/8/26.
//

import FHKCore
import FHKDomain
import FLibInjections
import FLibStorage

public extension FHKSplashRepository {

    static var live: Self {
        let storage = inject.fhkStorage
        
        var repository = Self()
        
        repository.loadSetting = { () throws(FHKAppError) in
            let responseDto: FHKRemoteConfigResponseDto = try await FHKAPI.Builder()
                .setPath(.remoteConfig)
                .setMethod(.GET)
                .build()
                .execute()
            
            return responseDto.toDomain()
        }

        repository.readLanguageCurrent = { () throws(FHKAppError) in
            try await storage.readDefaults(String.self, forKey: UserDefaultsKeys.languageKey)
        }
        
        repository.checkVersion = { params throws(FHKAppError) in
            let responseDto: FHKVersionResponseDto = try await FHKAPI.Builder()
                            .setPath(.appVersion)
                            .setMethod(.GET)
                            .setUrlParams(params.toDto())
                            .build()
                            .execute()
            
            return responseDto.toDomain()
        }

        return repository
    }
}
