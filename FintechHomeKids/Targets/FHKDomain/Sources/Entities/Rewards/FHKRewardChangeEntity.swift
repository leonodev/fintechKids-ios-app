//
//  FHKRewardChangeEntity.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 07/12/2026.
//

import Foundation

public struct FHKRewardChangeEntity: Sendable, Equatable, Identifiable, Hashable {
    public var id: String { ticketCode }
    public let ticketCode: String
    public let formattedDate: String
    public let barcodeUrl: String
    public let emailSent: Bool
    public let memberReward: FHKRewardMemberEntity
    
    public init(
        ticketCode: String,
        formattedDate: String,
        barcodeUrl: String,
        emailSent: Bool,
        memberReward: FHKRewardMemberEntity
    ) {
        self.ticketCode = ticketCode
        self.formattedDate = formattedDate
        self.barcodeUrl = barcodeUrl
        self.emailSent = emailSent
        self.memberReward = memberReward
    }
}


#if DEBUG
public extension FHKRewardChangeEntity {
    
    static var previewItem: Self {
        FHKRewardChangeEntity(ticketCode: "FHK-482910384756120",
                              formattedDate: "December 7, 2026 Time: 12:45",
                              barcodeUrl: "https://bwipjs-api.metafloor.com/?bcid=code128&text=FHK-482910384756120&includetext",
                              emailSent: true,
                              memberReward: FHKRewardMemberEntity.previewItem)
    }
}
#endif
