//
//  FHKCreateTaskParams.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 01/12/2026.
//

public struct FHKCreateTaskParams: Sendable, Equatable {
    public let name: String
    public let timeGranted: String
    public let coinsGranted: Int
    public let emailParent: String
    public let description: String
    public let status: String

    public init(name: String,
                timeGranted: String,
                coinsGranted: Int,
                emailParent: String,
                description: String,
                status: String = "enable"
    ) {
        self.name = name
        self.timeGranted = timeGranted
        self.coinsGranted = coinsGranted
        self.emailParent = emailParent
        self.description = description
        self.status = status
    }
}
