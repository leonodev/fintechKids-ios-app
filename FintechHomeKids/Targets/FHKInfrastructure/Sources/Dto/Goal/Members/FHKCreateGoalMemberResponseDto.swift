//
//  FHKCreateGoalMemberResponseDto.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 6/9/26.
//

import Foundation
import FHKDomain
import FHKCore

public struct FHKCreateGoalMemberResponseDto: BusinessModelProtocol {
    public let id: Int
    public let createdAt: String
    public let goalId: Int
    public let memberId: UUID
    public let rewardsSystemType: String
    public let rewardsSystemValue: Int
    public let accumulatedValue: Int
    public let parentEmail: String
    public let name: String
    public let parentId: Int
    public let updatedAt: String
    
    enum CodingKeys: String, CodingKey {
        case id
        case createdAt = "created_at"
        case goalId = "goal_id"
        case memberId = "member_id"
        case rewardsSystemType = "rewards_system_type"
        case rewardsSystemValue = "rewards_system_value"
        case accumulatedValue = "accumulated_value"
        case parentEmail = "parent_email"
        case name
        case parentId = "parent_id"
        case updatedAt = "updated_at"
    }
}

public extension FHKCreateGoalMemberResponseDto {
    func toDomain() -> FHKGoalMemberEntity {
        FHKGoalMemberEntity(
            id: self.id,
            createdAt: self.createdAt,
            goalId: self.goalId,
            memberId: self.memberId,
            rewardsSystemType: self.rewardsSystemType,
            rewardsSystemValue: self.rewardsSystemValue,
            accumulatedValue: self.accumulatedValue,
            parentEmail: self.parentEmail,
            name: self.name,
            parentId: self.parentId,
            updatedAt: self.updatedAt
        )
    }
}

public extension FHKGoalMemberEntity {
    func toDto() -> FHKCreateGoalMemberResponseDto {
        FHKCreateGoalMemberResponseDto(id: self.id,
                                       createdAt: self.createdAt,
                                       goalId:  self.goalId,
                                       memberId:  self.memberId,
                                       rewardsSystemType: self.rewardsSystemType,
                                       rewardsSystemValue: self.rewardsSystemValue,
                                       accumulatedValue:  self.accumulatedValue,
                                       parentEmail:  self.parentEmail,
                                       name:  self.name,
                                       parentId: self.parentId,
                                       updatedAt: self.updatedAt
        )
    }
}
