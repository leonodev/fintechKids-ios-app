//
//  FHKStateType.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 03/12/2026.
//

public enum FHKStateType: String, Equatable, Sendable, Encodable {
    case active = "active"
    case inactive = "inactive"
    
    public var value: String {
        return self.rawValue
    }
}
