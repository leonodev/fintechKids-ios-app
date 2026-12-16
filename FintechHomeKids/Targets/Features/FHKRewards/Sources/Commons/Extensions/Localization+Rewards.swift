//
//  Localization+Members.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 15/9/26.
//

import Foundation
import FHKDesignSystem

extension String {
    /// Resuelve la clave usando implícitamente el Bundle de ESTE módulo
    @MainActor
    var localized: String {
        self.localized(.module)
    }
    
    @MainActor
    func localizedWithParams(arguments: [CVarArg], bundle: Bundle = .module) -> String {
        let format = NSLocalizedString(self, tableName: nil, bundle: bundle, comment: "")
        return String(format: format, arguments: arguments)
    }
}
