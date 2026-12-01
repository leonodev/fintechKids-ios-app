//
//  FHKRegisterMembersParams.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 29/11/2026.
//

import Foundation

public struct FHKRegisterMemberParams: Sendable, Equatable, Encodable {
    public let emailParent: String
    public let identificationUUID: UUID
    public let memberName: String
    public let avatarName: String
    public let nameFamily: String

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
