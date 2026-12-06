//
//  FHKTasksRepository.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 27/9/26.
//

import Foundation
import FLibInjections
import FHKCore

// MARK: - Contract
public struct FHKTasksRepository: Sendable {
    public var createTask:
    @Sendable(FHKCreateTaskParams) async throws(FHKAppError) -> FHKCreateTaskEntity = { _ in
        throw FHKAppError.unknown }
    
    public var fetchTasks:
    @Sendable(_ isForce: Bool) async throws(FHKAppError) -> [FHKCreateTaskEntity] = {_ in
        throw FHKAppError.unknown }
    
    public var clearCache:
    @Sendable() async -> Void = {}
    
    public init() {}
}

// MARK: - KeyPath Access
public extension DependenciesInjection {
    
    var fhkTasksRepository: FHKTasksRepository {
        get { get(FHKTasksRepository.self, preview: .preview, testing: .test) }
        set { set(newValue, for: FHKTasksRepository.self) }
    }
}

// MARK: - Mocks & Previews
#if DEBUG
extension FHKTasksRepository {
    static var test: Self {
        Self()
    }
    
    static var preview: Self {
        var preview = Self()
        
        preview.createTask = { _ in
            FHKCreateTaskEntity.previewItem
        }
        
        preview.fetchTasks = { _ in
            [FHKCreateTaskEntity.previewItem]
        }
        
        preview.clearCache = { }
        
        return preview
    }
}
#endif
