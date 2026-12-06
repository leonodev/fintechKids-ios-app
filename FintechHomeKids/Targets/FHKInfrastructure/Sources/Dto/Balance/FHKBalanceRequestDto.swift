//
//  FHKBalanceRequestDto.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 06/12/2026.
//


import Foundation
import FHKDomain

public struct FHKBalanceRequestDto: Encodable, Sendable {
    public let coinObtained: Int
    public let timeObtained: String
 
    enum CodingKeys: String, CodingKey {
        case coinObtained = "coins_obtained"
        case timeObtained = "time_obtained"
    }
}

public extension FHKUpdateBalanceParams {
    func toDto() -> FHKBalanceRequestDto {
        FHKBalanceRequestDto(coinObtained: self.coinsObtained,
                             timeObtained: self.timeObtained
        )
    }
}
