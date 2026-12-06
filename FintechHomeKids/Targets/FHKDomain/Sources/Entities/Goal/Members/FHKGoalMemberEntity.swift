//
//  FHKGoalMemberEntity.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 6/9/26.
//

import Foundation
import FHKCore

public struct FHKGoalMemberEntity: DomainModelProtocol {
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
    public init(
        id: Int,
        createdAt: String,
        goalId: Int,
        memberId: UUID,
        rewardsSystemType: String,
        rewardsSystemValue: Int,
        accumulatedValue: Int,
        parentEmail: String,
        name: String,
        parentId: Int,
        updatedAt: String
    ) {
        self.id = id
        self.createdAt = createdAt
        self.goalId = goalId
        self.memberId = memberId
        self.rewardsSystemType = rewardsSystemType
        self.rewardsSystemValue = rewardsSystemValue
        self.accumulatedValue = accumulatedValue
        self.parentEmail = parentEmail
        self.name = name
        self.parentId = parentId
        self.updatedAt = updatedAt
    }
}

#if DEBUG

public extension FHKGoalMemberEntity {
    
    static var previewItem: Self {
        FHKGoalMemberEntity(id: 1,
                                  createdAt: Date().toUTC,
                                  goalId: 2,
                                  memberId: UUID(),
                                  rewardsSystemType: "coins",
                                  rewardsSystemValue: 50,
                                  accumulatedValue: 20,
                                  parentEmail: "parent@domian.com",
                                  name: "Go to park",
                                  parentId: 12,
                                  updatedAt: Date().toUTC
        )
    }
}

#endif
