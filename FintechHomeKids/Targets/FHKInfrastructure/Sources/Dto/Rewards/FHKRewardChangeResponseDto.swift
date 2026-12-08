//
//  FHKRewardChangeResponseDto.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 6/9/26.
//

import Foundation
import FHKDomain
import FHKCore

public struct FHKRewardChangeResponseDto: Decodable, Sendable {
    public let ticketCode: String
    public let formattedDate: String
    public let barcodeUrl: String
    public let emailSent: Bool
    public let memberReward: FHKRewardMemberResponseDto
    enum CodingKeys: String, CodingKey {
        case ticketCode = "ticket_code"
        case formattedDate = "formatted_date"
        case barcodeUrl = "barcode_url"
        case emailSent = "email_sent"
        case memberReward = "member_reward"
    }
}

public extension FHKRewardChangeResponseDto {
    func toDomain() -> FHKRewardChangeEntity {
        FHKRewardChangeEntity(
            ticketCode: self.ticketCode,
            formattedDate: self.formattedDate,
            barcodeUrl: self.barcodeUrl,
            emailSent: self.emailSent,
            memberReward: self.memberReward.toDomain()
        )
    }
}
