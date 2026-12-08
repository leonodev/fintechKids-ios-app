//
//  FHKUpdateBalanceParams.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 06/12/2026.
//

import Foundation

public struct FHKUpdateBalanceParams: Sendable, Encodable, Equatable {
    public let memberID: UUID
    public let coinsObtained: Int
    public let timeObtained: String
    
    public init(memberID: UUID,
                coinsObtained: Int,
                timeObtained: String
    ) {
        self.coinsObtained = coinsObtained
        self.timeObtained = timeObtained
        self.memberID = memberID
    }
}
