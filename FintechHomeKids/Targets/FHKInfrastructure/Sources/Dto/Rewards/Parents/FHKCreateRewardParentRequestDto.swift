//
//  FHKCreateRewardParentRequestDto.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 05/12/2026.
//

import Foundation
import FHKDomain

public struct FHKCreateRewardParentRequestDto: Sendable, Decodable, Encodable {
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
    func toDto() -> FHKCreateRewardParentRequestDto {
        FHKCreateRewardParentRequestDto(name: self.name,
                                        timeRequired: self.timeTequired,
                                        coinsRequired: self.coinsRequired,
                                        parentEmail: self.emailParent
        )
    }
}
