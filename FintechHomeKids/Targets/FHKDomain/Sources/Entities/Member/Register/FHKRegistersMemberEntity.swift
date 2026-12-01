//
//  FHKRegistersMemberEntity.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 6/9/26.
//

import Foundation
import SwiftUI
import FHKCore

public struct FHKRegistersMemberEntity: DomainModelProtocol {
    public let id: Int
    public let identificationUUID: UUID
    public let emailParent: String
    public let familyName: String
    public let memberName: String
    public let avatarName: String
    public let parentId: Int
    public let createdAt: String
    public let updatedAt: String
    public var iconName: String = "trash"
    
    public init(id: Int,
                identificationUUID: UUID,
                emailParent: String,
                familyName: String,
                memberName: String,
                avatarName: String = "boy_9",
                parentId: Int,
                createdAt: String,
                updatedAt: String
    ) {
        self.id = id
        self.identificationUUID = identificationUUID
        self.emailParent = emailParent
        self.familyName = familyName
        self.memberName = memberName
        self.avatarName = avatarName
        self.parentId = parentId
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}


#if DEBUG
public extension FHKRegistersMemberEntity {
    
    static var previewItem: Self {
        FHKRegistersMemberEntity(id: 1,
                              identificationUUID: UUID(),
                              emailParent: "email@test.com",
                              familyName: "Family premiew",
                              memberName: "Name premiew",
                              parentId: 1,
                              createdAt: "2026-11-28T22:13:02.451Z",
                              updatedAt: "2026-11-28T22:13:02.451Z"
        )
    }
}
#endif
