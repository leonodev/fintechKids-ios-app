//
//  FHKRewardParentParams.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 05/12/2026.
//

public struct FHKRewardParentParams: Sendable, Equatable, Encodable {
    public let name: String
    public let timeRequired: String
    public let coinsRequired: Int
    public let emailParent: String
    
    public init(name: String,
                timeRequired: String,
                coinsRequired: Int,
                emailParent: String
    ) {
        self.name = name
        self.timeRequired = timeRequired
        self.coinsRequired = coinsRequired
        self.emailParent = emailParent
    }
}
