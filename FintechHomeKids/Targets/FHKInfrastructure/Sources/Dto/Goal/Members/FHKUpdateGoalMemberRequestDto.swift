//
//  FHKUpdateGoalMemberRequestDto.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 13/12/2026.
//

import Foundation
import FHKDomain

public struct FHKUpdateGoalMemberRequestDto: Sendable, Decodable, Encodable {
    public let accumulatedValue: Int
    public let rewardsSystemType: String
    public let rewardsSystemValue: Int
    public let name: String

    enum CodingKeys: String, CodingKey {
        case accumulatedValue = "accumulated_value"
        case rewardsSystemType = "rewards_system_type"
        case rewardsSystemValue = "rewards_system_value"
        case name
    }
}


public extension FHKUpdateGoalMemberParams {
    func toDto() -> FHKUpdateGoalMemberRequestDto {
        FHKUpdateGoalMemberRequestDto(
            accumulatedValue: self.accumulatedValue,
            rewardsSystemType: self.rewardsSystemType,
            rewardsSystemValue: self.rewardsSystemValue,
            name: self.name
        )
    }
}
