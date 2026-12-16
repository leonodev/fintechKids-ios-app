//
//  FHKUpdateGoalMemberParams.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 13/12/2026.
//

import Foundation

public struct FHKUpdateGoalMemberParams: Sendable, Encodable, Equatable {
    public let accumulatedValue: Int
    public let rewardsSystemType: String
    public let rewardsSystemValue: Int
    public let name: String
    
    public init(accumulatedValue: Int,
                rewardsSystemType: String,
                rewardsSystemValue: Int,
                name: String
    ) {
        self.accumulatedValue = accumulatedValue
        self.rewardsSystemType = rewardsSystemType
        self.rewardsSystemValue = rewardsSystemValue
        self.name = name
    }
}
