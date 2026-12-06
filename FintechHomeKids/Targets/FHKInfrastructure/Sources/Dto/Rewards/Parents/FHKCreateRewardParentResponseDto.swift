//
//  FHKCreateRewardParentResponseDto.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 6/9/26.
//

import Foundation
import FHKCore
import FHKDomain

public struct FHKCreateRewardParentResponseDto: BusinessModelProtocol {
    public let id: Int
    public let createdAt: String
    public let name: String
    public let timeRequiered: String
    public let coinsRequired: Int
    public let emailParent: String
    public let parentId: Int
    public let updatedAt: String
    
    enum CodingKeys: String, CodingKey {
        case id
        case createdAt = "created_at"
        case name
        case timeRequiered = "time_required"
        case coinsRequired = "coins_required"
        case emailParent = "email_parent"
        case parentId = "parent_id"
        case updatedAt = "updated_at"
    }
}

extension FHKCreateRewardParentResponseDto: MappeableToDomain {
    public func toDomain() -> FHKRewardParentEntity {
        return FHKRewardParentEntity(
            id: self.id,
            createdAt: self.createdAt,
            name: self.name,
            timeRequiered: self.timeRequiered,
            coinsRequiered: self.coinsRequired,
            emailParent: self.emailParent,
            parentId: self.parentId,
            updatedAt: self.updatedAt
        )
    }
}

extension FHKRewardParentEntity {
    public func toDto() -> FHKCreateRewardParentResponseDto {
        return FHKCreateRewardParentResponseDto(
            id: self.id,
            createdAt: self.createdAt,
            name: self.name,
            timeRequiered: self.timeRequiered,
            coinsRequired: self.coinsRequiered,
            emailParent: self.emailParent,
            parentId: self.parentId,
            updatedAt: self.updatedAt
        )
    }
}
