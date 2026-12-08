//
//  FHKRewardMemberParams.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 07/12/2026.
//

import Foundation

public struct FHKRewardMemberParams: Sendable, Equatable {
    public let memberId: UUID
    public let parentEmail: String
    public let taskId: Int
    public let rewardId: Int?
    public let nameReward: String?
    public let claimedValue: String
    public let state: String
    
    public init(
        memberId: UUID,
        parentEmail: String,
        taskId: Int,
        rewardId: Int? = nil,
        nameReward: String? = nil,
        claimedValue: String,
        state: String = "PENDING"
    ) {
        self.memberId = memberId
        self.parentEmail = parentEmail
        self.taskId = taskId
        self.rewardId = rewardId
        self.nameReward = nameReward
        self.claimedValue = claimedValue
        self.state = state
    }
}
