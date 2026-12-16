//
//  FHKGoalParentEntity.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 01/12/2026.
//

import Foundation

public struct FHKGoalParentEntity: Sendable, Equatable, Identifiable {
    public let id: Int
    public let createdAt: String
    public let measureType: String
    public let status: FHKStateType
    public let emailParent: String
    public let name: String
    public let value: Int
    public let parentId: Int
    public let updatedAt: String
    
    public init(
        id: Int,
        createdAt: String,
        measureType: String,
        status: FHKStateType,
        emailParent: String,
        name: String,
        value: Int,
        parentId: Int,
        updatedAt: String
    ) {
        self.id = id
        self.createdAt = createdAt
        self.measureType = measureType
        self.status = status
        self.emailParent = emailParent
        self.name = name
        self.value = value
        self.parentId = parentId
        self.updatedAt = updatedAt
    }
}

#if DEBUG

public extension FHKGoalParentEntity {
    
    static var previewItem: Self {
        FHKGoalParentEntity(id: 0,
                            createdAt: "2026-12-03T11:01:49.243Z",
                            measureType: "coins",
                            status: .active,
                            emailParent: "parent@example.com",
                            name: "goal english",
                            value: 30,
                            parentId: 1,
                            updatedAt: "2026-12-03T11:01:49.243Z"
        )
    }
}

#endif
