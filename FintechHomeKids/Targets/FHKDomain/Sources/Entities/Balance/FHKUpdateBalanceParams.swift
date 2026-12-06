//
//  FHKUpdateBalanceParams.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 06/12/2026.
//

import Foundation

public struct FHKUpdateBalanceParams: Sendable, Encodable {
    public let coinsObtained: Int
    public let timeObtained: String
    
    public init(coinsObtained: Int, timeObtained: String) {
        self.coinsObtained = coinsObtained
        self.timeObtained = timeObtained
    }
}
