//
//  FHKCollectRewardRequestDto.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 07/12/2026.
//

import Foundation
import FHKDomain

public struct FHKRewardChangeRequestDto: Encodable, Sendable {
    public let memberId: UUID
    public let parentEmail: String
    public let taskId: Int
    public let rewardId: Int?
    public let nameReward: String?
    public let claimedValue: String
    public let state: String

    enum CodingKeys: String, CodingKey {
        case memberId = "member_id"
        case parentEmail = "parent_email"
        case taskId = "task_id"
        case rewardId = "reward_id"
        case nameReward = "name_reward"
        case claimedValue = "claimed_value"
        case state
    }
}

public extension FHKRewardChangeParams {
    func toDto() -> FHKRewardChangeRequestDto {
        FHKRewardChangeRequestDto(
            memberId: self.memberId,
            parentEmail: self.parentEmail,
            taskId: self.taskId,
            rewardId: self.rewardId,
            nameReward: self.nameReward,
            claimedValue: self.claimedValue,
            state: self.state
        )
    }
}
