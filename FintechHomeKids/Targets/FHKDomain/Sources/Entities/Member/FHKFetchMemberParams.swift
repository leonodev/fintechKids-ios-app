//
//  FHKFetchMemberParams.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 28/11/2026.
//

public struct FHKFetchMemberParams: Sendable, Equatable {
    public let emailParent: String

    public init(emailParent: String) {
        self.emailParent = emailParent
    }
}
