//
//  FHKBalanceEntity.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 15/9/26.
//

import Foundation
import FHKCore

public struct FHKBalanceEntity: Sendable, Equatable, Identifiable {
    public let id: Int
    public let createdAt: String
    public let memberId: UUID
    public let coinsObtained: Int
    public let timeObtained: String
    public let parentId: Int
    public let updatedAt: String
    public init(
        id: Int,
        createdAt: String,
        memberId: UUID,
        coinsObtained: Int,
        timeObtained: String,
        parentId: Int,
        updatedAt: String
    ) {
        self.id = id
        self.createdAt = createdAt
        self.memberId = memberId
        self.coinsObtained = coinsObtained
        self.timeObtained = timeObtained
        self.parentId = parentId
        self.updatedAt = updatedAt
    }
}

#if DEBUG

public extension FHKBalanceEntity {
    static var previewItem: Self {
        FHKBalanceEntity(id: 0,
                         createdAt: "2026-12-06T08:21:19.245Z",
                         memberId: UUID(),
                         coinsObtained: 100,
                         timeObtained: "2 hours",
                         parentId: 0,
                         updatedAt: "2026-12-06T08:21:19.245Z")
    }
}
#endif
