//
//  FHKMenuHomeItem.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 28/8/26.
//

public struct FHKMenuHomeItem: Sendable, Equatable {
    public let id: Int
    public let name: String
    public let icon: String
    public let label_localized_key: String
    public let active: Bool
    
    public init(id: Int,
                name: String,
                icon: String,
                label_localized_key: String,
                active: Bool
    ) {
        self.id = id
        self.name = name
        self.icon = icon
        self.label_localized_key = label_localized_key
        self.active = active
    }
}

#if DEBUG

public extension FHKMenuHomeItem {
    static var previewMenuHomeItem: FHKMenuHomeItem {
        FHKMenuHomeItem(id: 1, name: "payments", icon: "payments-icon", label_localized_key: "key_payments_title", active: true)
    }
}

#endif
