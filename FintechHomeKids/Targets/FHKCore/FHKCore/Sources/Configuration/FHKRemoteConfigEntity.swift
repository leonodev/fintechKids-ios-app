//
//  FHKRemoteConfigEntity.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 28/11/2026.
//

import Foundation

public struct FHKRemoteConfigEntity: Sendable, Equatable {
    public let cachedTimeExpiration: Int
    public let enabledLanguages: [String: Bool]
    public let menusBottomBarEnables: [FHKMenuHomeItem]
    public let updatedAt: String
    
    public init(cachedTimeExpiration: Int,
                enabledLanguages: [String : Bool],
                menusBottomBarEnables: [FHKMenuHomeItem],
                updatedAt: String
    ) {
        self.cachedTimeExpiration = cachedTimeExpiration
        self.enabledLanguages = enabledLanguages
        self.menusBottomBarEnables = menusBottomBarEnables
        self.updatedAt = updatedAt
    }
}

