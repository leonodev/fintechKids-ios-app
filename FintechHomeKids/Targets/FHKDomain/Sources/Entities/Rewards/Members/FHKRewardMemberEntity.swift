//
//  FHKRewardMemberEntity.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 07/12/2026.
//

import Foundation

public struct FHKRewardMemberEntity: Sendable, Equatable, Identifiable, Hashable {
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
    public let member: FHKMemberEntity

    public init(
        id: Int,
        createdAt: String,
        rewardId: Int?,
        taskId: Int?,
        ticketCode: String?,
        parentEmail: String,
        nameReward: String,
        nameTask: String?,
        claimedValue: String,
        state: String,
        parentId: Int,
        updatedAt: String,
        member: FHKMemberEntity
    ) {
        self.id = id
        self.createdAt = createdAt
        self.rewardId = rewardId
        self.taskId = taskId
        self.ticketCode = ticketCode
        self.parentEmail = parentEmail
        self.nameReward = nameReward
        self.nameTask = nameTask
        self.claimedValue = claimedValue
        self.state = state
        self.parentId = parentId
        self.updatedAt = updatedAt
        self.member = member
    }
}

#if DEBUG
public extension FHKRewardMemberEntity {
    
    static var previewItem: Self {
        FHKRewardMemberEntity(id: 0,
                              createdAt: "2026-12-07T11:49:03.490Z",
                              rewardId: 1,
                              taskId: 2,
                              ticketCode: "FSDWWE3453",
                              parentEmail: "user@example.com",
                              nameReward: "PARK",
                              nameTask: "HOMEWORK",
                              claimedValue: "claimed",
                              state: "PENDING",
                              parentId: 0,
                              updatedAt: "2026-12-07T11:49:03.490Z",
                              member: FHKMemberEntity.previewItem)
    }
}
#endif
