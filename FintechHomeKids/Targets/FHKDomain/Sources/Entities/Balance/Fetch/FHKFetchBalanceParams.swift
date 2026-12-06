//
//  FHKFetchBalanceParams.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 06/12/2026.
//

import Foundation

public struct FHKFetchBalanceParams: Sendable, Encodable {
    public let memberId: UUID
    public let parentEmail: String
    
    public init(memberId: UUID, parentEmail: String) {
        self.memberId = memberId
        self.parentEmail = parentEmail
    }
}

