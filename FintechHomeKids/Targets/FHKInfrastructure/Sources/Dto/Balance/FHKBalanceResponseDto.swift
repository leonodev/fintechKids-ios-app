//
//  FHKBalanceResponseDto.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 06/12/2026.
//

import Foundation
import FHKDomain

public struct FHKBalanceResponseDto: Decodable, Sendable {
    public let id: Int
    public let createdAt: String
    public let memberId: UUID
    public let coinsObtained: Int
    public let timeObtained: String
    public let parentId: Int
    public let updatedAt: String
    enum CodingKeys: String, CodingKey {
        case id
        case createdAt = "created_at"
        case memberId = "member_id"
        case coinsObtained = "coins_obtained"
        case timeObtained = "time_obtained"
        case parentId = "parent_id"
        case updatedAt = "updated_at"
    }
}
public extension FHKBalanceResponseDto {
    func toDomain() -> FHKBalanceEntity {
        FHKBalanceEntity(
            id: self.id,
            createdAt: self.createdAt,
            memberId: self.memberId,
            coinsObtained: self.coinsObtained,
            timeObtained: self.timeObtained,
            parentId: self.parentId,
            updatedAt: self.updatedAt
        )
    }
}
