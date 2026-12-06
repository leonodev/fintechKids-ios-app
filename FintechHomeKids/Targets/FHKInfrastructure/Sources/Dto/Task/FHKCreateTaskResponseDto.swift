//
//  FHKCreateTaskResponseDto.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 01/12/2026.
//

import Foundation
import FHKDomain

public struct FHKCreateTaskResponseDto: Decodable, Sendable {
    public let id: Int
    public let createdAt: String
    public let name: String
    public let timeGranted: String
    public let coinsGranted: Int
    public let emailParent: String
    public let description: String
    public let status: String
    public let parentId: Int
    public let updatedAt: String
    
    enum CodingKeys: String, CodingKey {
        case id
        case createdAt = "created_at"
        case name
        case timeGranted = "time_granted"
        case coinsGranted = "coins_granted"
        case emailParent = "email_parent"
        case description
        case status
        case parentId = "parent_id"
        case updatedAt = "updated_at"
    }
}

public extension FHKCreateTaskResponseDto {
    func toDomain() -> FHKCreateTaskEntity {
        FHKCreateTaskEntity(
            id: self.id,
            createdAt: self.createdAt,
            name: self.name,
            timeGranted: self.timeGranted,
            coinsGranted: self.coinsGranted,
            emailParent: self.emailParent,
            description: self.description,
            status: self.status,
            parentId: self.parentId,
            updatedAt: self.updatedAt
        )
    }
}

public extension FHKCreateTaskEntity {
    
    func toDto() -> FHKCreateTaskResponseDto {
        FHKCreateTaskResponseDto(id: self.id,
                                 createdAt: self.createdAt,
                                 name: self.name,
                                 timeGranted: self.timeGranted,
                                 coinsGranted: self.coinsGranted,
                                 emailParent: self.emailParent,
                                 description: self.description,
                                 status: self.status,
                                 parentId: self.parentId,
                                 updatedAt: self.updatedAt
        )
    }
}
