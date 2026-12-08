//
//  FHKCreateRewardParentRequestDto.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 05/12/2026.
//

import Foundation
import FHKDomain

public struct FHKRewardParentRequestDto: Sendable, Decodable, Encodable {
    public let name: String
    public let timeRequired: String
    public let coinsRequired: Int
    public let parentEmail: String

    enum CodingKeys: String, CodingKey {
        case name
        case timeRequired = "time_required"
        case coinsRequired = "coins_required"
        case parentEmail = "email_parent"
        
    }
}

public extension FHKRewardParentParams {
    func toDto() -> FHKRewardParentRequestDto {
        FHKRewardParentRequestDto(name: self.name,
                                  timeRequired: self.timeRequired,
                                  coinsRequired: self.coinsRequired,
                                  parentEmail: self.emailParent
        )
    }
}
