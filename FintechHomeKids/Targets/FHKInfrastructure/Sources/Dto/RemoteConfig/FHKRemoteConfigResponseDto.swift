//
//  FHKRemoteConfigResponseDto.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 28/11/2026.
//

import FHKDomain
import FHKCore

public struct FHKRemoteConfigResponseDto: Decodable, Sendable {
    public let cachedTimeExpiration: Int
    public let enabledLanguages: [String: Bool]
    public let menusBottomBarEnables: [FHKMenuHomeItemDto]
    public let updatedAt: String
    
    enum CodingKeys: String, CodingKey {
        case cachedTimeExpiration = "cached_time_expiration"
        case enabledLanguages = "enabled_languages"
        case menusBottomBarEnables = "menus_bottom_bar_enables"
        case updatedAt = "updated_at"
    }
}

public extension FHKRemoteConfigResponseDto {
    func toDomain() -> FHKRemoteConfigEntity {
        FHKRemoteConfigEntity(cachedTimeExpiration: self.cachedTimeExpiration,
                              enabledLanguages: self.enabledLanguages,
                              menusBottomBarEnables: self.menusBottomBarEnables.map { $0.toDomain() },
                              updatedAt: self.updatedAt
        )
    }
}
