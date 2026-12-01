//
//  FHKMemberRewardCollectedResponseDto.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 6/9/26.
//

import Foundation
import FHKDomain
import FHKCore

public struct FHKMemberRewardCollectedResponseDto: Decodable, Sendable {
    public let id: Int
    public let createdAt: String
    public let rewardId: Int
    public let taskId: Int
    public let parentEmail: String
    public let nameReward: String
    public let nameTask: String
    public let claimedValue: String
    public let state: String
    public let parentId: Int
    public let updatedAt: String
    public let member: FHKRegisterMemberResponseDto
    
    enum CodingKeys: String, CodingKey {
            case id
            case createdAt = "created_at"
            case rewardId = "reward_id"
            case taskId = "task_id"
            case parentEmail = "parent_email"
            case nameReward = "name_reward"
            case nameTask = "name_task"
            case claimedValue = "claimed_value"
            case state
            case parentId = "parent_id"
            case updatedAt = "updated_at"
            case member
        }
}

public extension FHKMemberRewardCollectedResponseDto {
    func toDomain() -> FHKRewardCollectedEntity {
        FHKRewardCollectedEntity(id: self.id,
                                 createdDate: self.createdAt,
                                 updatedAt: self.updatedAt,
                                 rewardId: self.rewardId,
                                 member: self.member.toDomain(),
                                 parentEmail: self.parentEmail,
                                 parentId: self.parentId,
                                 nameReward: self.nameReward,
                                 claimedValue: self.claimedValue,
                                 state: self.state,
                                 taskId: self.taskId,
                                 taskName: self.nameTask
        )
    }
}

public extension FHKRewardCollectedEntity {
    func toDto() -> FHKMemberRewardCollectedResponseDto {
        FHKMemberRewardCollectedResponseDto(id: self.id,
                                            createdAt: self.createdDate,
                                            rewardId: self.rewardId,
                                            taskId: self.taskId,
                                            parentEmail: self.parentEmail,
                                            nameReward: self.nameReward,
                                            nameTask: self.taskName,
                                            claimedValue: self.claimedValue,
                                            state: self.state,
                                            parentId: self.parentId,
                                            updatedAt: self.updatedAt,
                                            member: self.member.toDto()
        )
    }
}
