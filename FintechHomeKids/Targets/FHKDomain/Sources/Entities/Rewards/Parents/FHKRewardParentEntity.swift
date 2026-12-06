//
//  FHKRewardParentEntity.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 6/9/26.
//

import Foundation
import FHKCore

public struct FHKRewardParentEntity: DomainModelProtocol {
    public let id: Int
    public let createdAt: String
    public let name: String
    public let timeRequiered: String
    public let coinsRequiered: Int
    public let emailParent: String
    public let parentId: Int
    public let updatedAt: String
    
    public init(
        id: Int,
        createdAt: String,
        name: String,
        timeRequiered: String,
        coinsRequiered: Int,
        emailParent: String,
        parentId: Int,
        updatedAt: String
    ) {
        self.id = id
        self.createdAt = createdAt
        self.name = name
        self.timeRequiered = timeRequiered
        self.coinsRequiered = coinsRequiered
        self.emailParent = emailParent
        self.parentId = parentId
        self.updatedAt = updatedAt
    }
}

public extension FHKRewardParentEntity {
    /// Return cost of rewards in hours 
    var requiredHours: Int {
        timeRequiered.asHours
    }
}


#if DEBUG
public extension FHKRewardParentEntity {
    static func previewItem(_ count: Int) -> [Self] {
        var previewItems = [Self]()
        
        for i in 1...count {
            let item = FHKRewardParentEntity(id: i,
                                             createdAt: Date().toUTC,
                                             name: "Go to Karting \(i)",
                                             timeRequiered: "6 hours",
                                             coinsRequiered: 300,
                                             emailParent: "parent@domain.com",
                                             parentId: 1,
                                             updatedAt: "2026-12-05T07:29:50.641Z")
            
            previewItems.append(item)
        }
        
        return previewItems
    }
    
    static var previewItem: Self {
        FHKRewardParentEntity(id: 1,
                              createdAt: Date().toUTC,
                              name: "Go to Karting",
                              timeRequiered: "6 hours",
                              coinsRequiered: 300,
                              emailParent: "parent@domain.com",
                              parentId: 1,
                              updatedAt: "2026-12-05T07:29:50.641Z")
        
    }
}

#endif
