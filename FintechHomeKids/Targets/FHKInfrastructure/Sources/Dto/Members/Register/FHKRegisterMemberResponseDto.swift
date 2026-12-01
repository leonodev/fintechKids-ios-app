//
//  FHKRegisterMemberResponseDto.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 28/11/2026.
//

import Foundation
import FHKDomain

public struct FHKRegisterMemberResponseDto: Decodable, Sendable {
    public let id: Int
    public let identificationUuid: UUID
    public let emailParent: String
    public let nameFamily: String
    public let memberName: String
    public let avatarName: String
    public let parentId: Int
    public let createdAt: String
    public let updatedAt: String

    enum CodingKeys: String, CodingKey {
        case id
        case identificationUuid = "identification_uuid"
        case emailParent = "email_parent"
        case nameFamily = "name_family"
        case memberName = "member_name"
        case avatarName = "avatar_name"
        case parentId = "parent_id"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

public extension FHKRegisterMemberResponseDto {
    func toDomain() -> FHKRegistersMemberEntity {
        FHKRegistersMemberEntity(
            id: self.id,
            identificationUUID: self.identificationUuid,
            emailParent: self.emailParent,
            familyName: self.nameFamily,
            memberName: self.memberName,
            avatarName: self.avatarName,
            parentId: self.parentId,
            createdAt: self.createdAt,
            updatedAt: self.updatedAt
        )
    }
}

public extension FHKRegistersMemberEntity {
    func toDto() -> FHKRegisterMemberResponseDto {
        FHKRegisterMemberResponseDto(id: self.id,
                                   identificationUuid: self.identificationUUID,
                                   emailParent: self.emailParent,
                                   nameFamily: self.familyName,
                                   memberName: self.memberName,
                                   avatarName: self.avatarName,
                                   parentId: self.parentId,
                                   createdAt: self.createdAt,
                                   updatedAt: self.updatedAt
        )
    }
}
