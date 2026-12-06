//
//  FHKTaskRequestDto.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 01/12/2026.
//

import Foundation
import FHKDomain

public struct FHKCreateTaskRequestDto: Encodable, Sendable {
    public let name: String
    public let timeGranted: String
    public let coinsGranted: Int
    public let emailParent: String
    public let description: String
    public let status: String
    
    
    enum CodingKeys: String, CodingKey {
        case name
        case timeGranted = "time_granted"
        case coinsGranted = "coins_granted"
        case emailParent = "email_parent"
        case description
        case status
    }
}

public extension FHKCreateTaskParams {
    func toDto() -> FHKCreateTaskRequestDto {
        FHKCreateTaskRequestDto(
            name: self.name,
            timeGranted: self.timeGranted,
            coinsGranted: self.coinsGranted,
            emailParent: self.emailParent,
            description: self.description,
            status: self.status
        )
    }
}
