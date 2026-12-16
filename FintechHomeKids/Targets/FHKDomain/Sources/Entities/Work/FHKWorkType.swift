//
//  FHKWorkType.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 20/9/26.
//

public enum FHKWorkType: String, Equatable, Sendable, Codable {
    case time = "time"
    case coins = "coins"
    
    public var value: String {
        return self.rawValue
    }
}

public enum FHKRewardDestinationType: Equatable, Sendable {
    case sendToSavings
    case changeByRewards
    case assignToGoal
}
