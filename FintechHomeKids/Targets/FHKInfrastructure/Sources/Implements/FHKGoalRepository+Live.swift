//
//  FHKGoalRepository+Live.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 6/9/26.
//

import Foundation
import FHKDomain
import FLibInjections
import FHKCore
import FLibUtils

public extension FHKGoalRepository {
    
    static var live: Self {
        let cache = GoalsLiveCached()
        var goalsRepository = Self()
        //let emailParent = inject.fhkConfiguration.parentMail() ?? ""
        
        /// Create a new goal by parent
        goalsRepository.createParentGoal = { params throws(FHKAppError) in
            let responseDto: FHKCreateGoalParentResponseDto = try await FHKAPI.Builder()
                .setPath(.goalsParent)
                .setBody(body: params.toDto())
                .setMethod(.POST)
                .build()
                .execute()
            
            return responseDto.toDomain()
        }
        
        
        /// Get all goal's parent
        goalsRepository.fetchParentGoals = { isForceRefresh throws(FHKAppError) in
            if let cachedList = await cache.getGoalsParentCache(forceRefresh: isForceRefresh) {
                Logger.info("📦 Return Goal Member list cached")
                return cachedList
            }
            
            Logger.info("🌐 Getting Goals Member list from backend")
            let responseDto: [FHKCreateGoalParentResponseDto] = try await FHKAPI.Builder()
                .setPath(.goalsParent)
                .setMethod(.GET)
                .build()
                .execute()
            
            await cache.setGoalsParentCache(responseDto.map { $0.toDomain() })
            return responseDto.map { $0.toDomain() }
        }
        
        
        /// Create a new goal by member
        goalsRepository.createMemberGoal = { params throws(FHKAppError) in
            let responseDto: FHKCreateGoalMemberResponseDto = try await FHKAPI.Builder()
                .setPath(.goalsParent)
                .setBody(body: params.toDto())
                .setMethod(.POST)
                .build()
                .execute()
            
            return responseDto.toDomain()
        }
        
        /// Get all goal's member
        goalsRepository.fetchMemberGoals = { isForceRefresh throws(FHKAppError) in
            if let cachedList = await cache.getGoalsMemberCache(forceRefresh: isForceRefresh) {
                Logger.info("📦 Return Goals list cached")
                return cachedList
            }
            
            Logger.info("🌐 Getting Goals list from backend")
            let responseDto: [FHKCreateGoalMemberResponseDto] = try await FHKAPI.Builder()
                .setPath(.goalsMember)
                .setMethod(.GET)
                .build()
                .execute()
            
            await cache.setGoalsMemberCache(responseDto.map { $0.toDomain() })
            return responseDto.map { $0.toDomain() }
        }

        goalsRepository.clearCache = {
            await cache.clearCache()
        }
        
        return goalsRepository
    }
}

private final actor GoalsLiveCached {
    var goalsMemberCache: CachedData<[FHKGoalMemberEntity]>?
    var goalsParentCache: CachedData<[FHKGoalParentEntity]>?
    
    /// Member
    func getGoalsMemberCache(forceRefresh: Bool) async -> [FHKGoalMemberEntity]? {
        guard !forceRefresh, let cache = goalsMemberCache, await !cache.isExpired() else {
            return nil
        }
        return cache.content
    }
    
    func setGoalsMemberCache(_ list: [FHKGoalMemberEntity]) {
        self.goalsMemberCache = CachedData(content: list)
    }
    
    
    /// Parent
    func getGoalsParentCache(forceRefresh: Bool) async -> [FHKGoalParentEntity]? {
        guard !forceRefresh, let cache = goalsParentCache, await !cache.isExpired() else {
            return nil
        }
        return cache.content
    }
    
    func setGoalsParentCache(_ list: [FHKGoalParentEntity]) {
        self.goalsParentCache = CachedData(content: list)
    }
    
    func clearCache() async {
        self.goalsMemberCache = nil
        self.goalsMemberCache = nil
    }
}
