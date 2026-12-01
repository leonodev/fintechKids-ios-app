//
//  FHKRegisterMemberRequestDto.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 29/11/2026.
//

import Foundation
import FHKDomain

public struct FHKRegisterMemberRequestDto: Sendable, Equatable, Encodable {
    public let emailParent: String
    public let identificationUUID: UUID
    public let memberName: String
    public let avatarName: String
    public let nameFamily: String
    
    enum CodingKeys: String, CodingKey {
        case emailParent = "email_parent"
        case identificationUUID = "identification_uuid"
        case memberName = "member_name"
        case avatarName = "avatar_name"
        case nameFamily = "name_family"
    }

    public init(
        emailParent: String,
        identificationUUID: UUID,
        memberName: String,
        avatarName: String,
        nameFamily: String
    ) {
        self.emailParent = emailParent
        self.identificationUUID = identificationUUID
        self.memberName = memberName
        self.avatarName = avatarName
        self.nameFamily = nameFamily
    }
}


public extension FHKRegisterMemberParams {
    func toDto() -> FHKRegisterMemberRequestDto {
        FHKRegisterMemberRequestDto(emailParent: self.emailParent,
                                    identificationUUID: self.identificationUUID,
                                    memberName: self.memberName,
                                    avatarName: self.avatarName,
                                    nameFamily: self.nameFamily
        )
    }
}


public extension Array where Element == FHKRegisterMemberParams {
    func toDto() -> [FHKRegisterMemberRequestDto] {
        self.map { $0.toDto() }
    }
}
