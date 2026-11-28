//
//  FHKMenuHomeItemDto.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 28/11/2026.
//

import FHKDomain
import FHKCore

public struct FHKMenuHomeItemDto: Decodable, Sendable {
    public let id: Int
    public let name: String
    public let icon: String
    public let labelLocalizedKey: String
    public let active: Bool
    
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case icon
        case labelLocalizedKey = "label_localized_key"
        case active
    }
}

public extension FHKMenuHomeItemDto {
    func toDomain() -> FHKMenuHomeItem {
        FHKMenuHomeItem(id: self.id,
                        name: self.name,
                        icon: self.icon,
                        label_localized_key: self.labelLocalizedKey,
                        active: self.active
        )
    }
}
