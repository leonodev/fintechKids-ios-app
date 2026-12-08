//
//  FHKRewardMemberResponseDto.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 07/12/2026.
//

import Foundation
import FHKDomain
public struct FHKRewardMemberResponseDto: Decodable, Sendable {
    public let id: Int
    public let createdAt: String
    public let rewardId: Int?
    public let taskId: Int?
    public let ticketCode: String?
    public let parentEmail: String
    public let nameReward: String
    public let nameTask: String?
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
        case ticketCode = "ticket_code"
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
public extension FHKRewardMemberResponseDto {
    func toDomain() -> FHKRewardMemberEntity {
        FHKRewardMemberEntity(
            id: self.id,
            createdAt: self.createdAt,
            rewardId: self.rewardId,
            taskId: self.taskId,
            ticketCode: self.ticketCode,
            parentEmail: self.parentEmail,
            nameReward: self.nameReward,
            nameTask: self.nameTask,
            claimedValue: self.claimedValue,
            state: self.state,
            parentId: self.parentId,
            updatedAt: self.updatedAt,
            member: self.member.toDomain()
        )
    }
}
