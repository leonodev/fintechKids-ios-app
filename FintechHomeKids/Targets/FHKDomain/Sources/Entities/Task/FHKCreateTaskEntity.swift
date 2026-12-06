//
//  FHKCreateTaskEntity.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 26/9/26.
//

import Foundation
import FHKCore

public struct FHKCreateTaskEntity: DomainModelProtocol {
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
    
    public init(id: Int,
                createdAt: String,
                name: String,
                timeGranted: String,
                coinsGranted: Int,
                emailParent: String,
                description: String,
                status: String,
                parentId: Int,
                updatedAt: String
    ) {
        self.id = id
        self.createdAt = createdAt
        self.name = name
        self.timeGranted = timeGranted
        self.coinsGranted = coinsGranted
        self.emailParent = emailParent
        self.description = description
        self.status = status
        self.parentId = parentId
        self.updatedAt = updatedAt
    }
}


#if DEBUG
public extension FHKCreateTaskEntity {
    
    static var previewItem: Self {
        FHKCreateTaskEntity(id: 0,
                            createdAt: "2026-12-01T11:44:47.788Z",
                            name: "make homework",
                            timeGranted: "2 hour",
                            coinsGranted: 20,
                            emailParent: "user@example.com",
                            description: "",
                            status: "String",
                            parentId: 0,
                            updatedAt: "2026-12-01T11:44:47.788Z"
        )
    }
}
#endif
