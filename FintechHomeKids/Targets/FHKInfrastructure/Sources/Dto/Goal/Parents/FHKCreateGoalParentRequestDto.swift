//
//  FHKCreateGoalParentRequestDto.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 02/12/2026.
//

import Foundation
import FHKDomain

public struct FHKCreateGoalParentRequestDto: Encodable, Sendable {
    public let measureType: String
    public let status: String
    public let emailParent: String
    public let name: String
    public let value: Int

    enum CodingKeys: String, CodingKey {
        case measureType = "measure_type"
        case status
        case emailParent = "email_parent"
        case name
        case value
    }
}

public extension FHKGoalParentParams {
    func toDto() -> FHKCreateGoalParentRequestDto {
        FHKCreateGoalParentRequestDto(
            measureType: self.measureType,
            status: self.status.value,
            emailParent: self.emailParent,
            name: self.name,
            value: self.value
        )
    }
}
