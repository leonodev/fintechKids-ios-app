//
//  FHKRewardCollectedEntity.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 6/9/26.
//

import Foundation
import FHKCore

public struct FHKRewardCollectedEntity: DomainModelProtocol {
    public let id: Int
    public let createdDate: String
    public let updatedAt: String
    public let rewardId: Int
    public let member: FHKRegistersMemberEntity
    public let parentEmail: String
    public let parentId: Int
    public let nameReward: String
    public let claimedValue: String
    public let state: String
    public let taskId: Int
    public let taskName: String
   
    public init(id: Int,
                createdDate: String,
                updatedAt: String,
                rewardId: Int,
                member: FHKRegistersMemberEntity,
                parentEmail: String,
                parentId: Int,
                nameReward: String,
                claimedValue: String,
                state: String,
                taskId: Int,
                taskName: String
    ) {
        self.id = id
        self.createdDate = createdDate
        self.updatedAt = updatedAt
        self.rewardId = rewardId
        self.member = member
        self.parentEmail = parentEmail
        self.parentId = parentId
        self.nameReward = nameReward
        self.claimedValue = claimedValue
        self.state = state
        self.taskId = taskId
        self.taskName = taskName
    }
}

#if DEBUG
public extension FHKRewardCollectedEntity {
    static func previewItem(_ count: Int) -> [Self] {
        var previewItems = [Self]()
        
        for i in 1...count {
            let item = FHKRewardCollectedEntity(id: i,
                                                createdDate: Date().toUTC,
                                                updatedAt: Date().toUTC,
                                                rewardId: 123,
                                                member: FHKRegistersMemberEntity.previewItem,
                                                parentEmail: "parent@domain.com",
                                                parentId: 2,
                                                nameReward: "Go to Karting \(i)",
                                                claimedValue: "200 KidsCoins",
                                                state: "PENDING",
                                                taskId: 12,
                                                taskName: "pass the school term exams")
            previewItems.append(item)
        }
        
        return previewItems
    }
}

#endif
