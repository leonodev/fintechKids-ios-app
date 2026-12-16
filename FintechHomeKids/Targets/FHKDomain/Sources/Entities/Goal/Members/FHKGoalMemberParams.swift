//
//  FHKGoalMemberParams.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 04/12/2026.
//

import Foundation

public struct FHKGoalMemberParams: Sendable, Encodable, Equatable {
    public let goalId: Int
    public let memberId: UUID
    public let rewardsSystemType: String
    public let rewardsSystemValue: Int
    public let accumulatedValue: Int
    public let parentEmail: String
    public let name: String

    public init(goalId: Int,
                memberId: UUID,
                rewardsSystemType: String,
                rewardsSystemValue: Int,
                accumulatedValue: Int,
                parentEmail: String,
                name: String
    ) {
        self.goalId = goalId
        self.memberId = memberId
        self.rewardsSystemType = rewardsSystemType
        self.rewardsSystemValue = rewardsSystemValue
        self.accumulatedValue = accumulatedValue
        self.parentEmail = parentEmail
        self.name = name
    }
}
