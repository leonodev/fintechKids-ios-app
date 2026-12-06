//
//  FHKCreateGoalMemberRequestDto.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 04/12/2026.
//

import Foundation
import FHKDomain

public struct FHKCreateGoalMemberRequestDto: Sendable, Decodable, Encodable {
    public let goalId: Int
    public let memberId: UUID
    public let rewardsSystemType: String
    public let rewardsSystemValue: Int
    public let accumulatedValue: Int
    public let parentEmail: String
    public let name: String

    enum CodingKeys: String, CodingKey {
        case goalId = "goal_id"
        case memberId = "member_id"
        case rewardsSystemType = "rewards_system_type"
        case rewardsSystemValue = "rewards_system_value"
        case accumulatedValue = "accumulated_value"
        case parentEmail = "parent_email"
        case name
    }
}

public extension FHKGoalMemberParams {
    func toDto() -> FHKCreateGoalMemberRequestDto {
        FHKCreateGoalMemberRequestDto(
            goalId: self.goalId,
            memberId: self.memberId,
            rewardsSystemType: self.rewardsSystemType,
            rewardsSystemValue: self.rewardsSystemValue,
            accumulatedValue: self.accumulatedValue,
            parentEmail: self.parentEmail,
            name: self.name
        )
    }
}
