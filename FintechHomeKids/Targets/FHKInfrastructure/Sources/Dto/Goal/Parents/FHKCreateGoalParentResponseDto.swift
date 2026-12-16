//
//  FHKCreateGoalParentResponseDto.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 01/12/2026.
//

import Foundation
import FHKDomain

public struct FHKCreateGoalParentResponseDto: Decodable, Sendable {
    public let id: Int
    public let createdAt: String
    public let measureType: String
    public let status: FHKStateType
    public let emailParent: String
    public let name: String
    public let value: Int
    public let parentId: Int
    public let updatedAt: String

    enum CodingKeys: String, CodingKey {
        case id
        case createdAt = "created_at"
        case measureType = "measure_type"
        case status
        case emailParent = "email_parent"
        case name
        case value
        case parentId = "parent_id"
        case updatedAt = "updated_at"
    }
}

public extension FHKCreateGoalParentResponseDto {
    func toDomain() -> FHKGoalParentEntity {
        
        return FHKGoalParentEntity(id: self.id,
                            createdAt: self.createdAt,
                            measureType: self.measureType,
                            status: self.status,
                            emailParent: self.emailParent,
                            name: self.name,
                            value: self.value,
                            parentId: self.parentId,
                            updatedAt: self.updatedAt
        )
    }
}

public extension FHKGoalParentEntity {
    func toDto() -> FHKCreateGoalParentResponseDto {
        FHKCreateGoalParentResponseDto(id: self.id,
                                       createdAt: self.createdAt,
                                       measureType: self.measureType,
                                       status: self.status,
                                       emailParent: self.emailParent,
                                       name: self.name,
                                       value: self.value,
                                       parentId: self.parentId,
                                       updatedAt: self.updatedAt
        )
    }
}
