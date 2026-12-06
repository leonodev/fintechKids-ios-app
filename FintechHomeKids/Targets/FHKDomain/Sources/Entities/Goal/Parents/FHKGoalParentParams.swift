//
//  FHKGoalParentParams.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 01/12/2026.
//

public struct FHKGoalParentParams: Sendable, Encodable {
    public let measureType: String
    public let status: FHKStateType
    public let emailParent: String
    public let name: String
    public let value: Int

    public init(measureType: String,
                status: FHKStateType = .active,
                emailParent: String,
                name: String,
                value: Int
    ) {
        self.measureType = measureType
        self.status = status
        self.emailParent = emailParent
        self.name = name
        self.value = value
    }
}
