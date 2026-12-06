//
//  FHKTasksRepository+Live.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 27/9/26.
//

import Foundation
import FHKDomain
import FLibInjections
import FHKCore
import FLibUtils

public extension FHKTasksRepository {
    
    static var live: Self {
        let cache = TasksLiveCached()
        var tasksRepository = Self()
        let emailParent = inject.fhkConfiguration.parentMail() ?? ""
        
        tasksRepository.createTask = { params throws(FHKAppError) in
            let responseDto: FHKCreateTaskResponseDto = try await FHKAPI.Builder()
                            .setPath(.task)
                            .setMethod(.POST)
                            .setBody(body: params.toDto())
                            .build()
                            .execute()
            
            return responseDto.toDomain()
        }
        
        tasksRepository.fetchTasks = { forceRefresh throws(FHKAppError) in
            if let cachedList = await cache.getValidTasksCache(forceRefresh: forceRefresh) {
                Logger.info("📦 Return Tasks list cached")
                return cachedList
            }
            
            Logger.info("🌐 Getting Tasks list from backend")
            
            let responseDto: [FHKCreateTaskResponseDto] = try await FHKAPI.Builder()
                .setPath(.task)
                .set(urlParam: "email_parent", value: emailParent)
                .setMethod(.GET)
                .build()
                .execute()
            
            await cache.setTasksCache(responseDto.map { $0.toDomain() })
            return responseDto.map { $0.toDomain() }
        }
        
        tasksRepository.clearCache = {
            await cache.clearCache()
        }
        
        return tasksRepository
    }
}


private final actor TasksLiveCached {
    private var tasksCache: CachedData<[FHKCreateTaskEntity]>?
    
    func getValidTasksCache(forceRefresh: Bool) async -> [FHKCreateTaskEntity]? {
        guard !forceRefresh, let cache = tasksCache, await !cache.isExpired() else {
            return nil
        }
        return cache.content
    }
    
    func setTasksCache(_ list: [FHKCreateTaskEntity]) {
        self.tasksCache = CachedData(content: list)
    }
    
    public func clearCache() async {
        self.tasksCache = nil
    }
}
