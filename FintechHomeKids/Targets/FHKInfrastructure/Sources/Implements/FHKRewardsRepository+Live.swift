//
//  FHKRewardsRepository+Live.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 21/9/26.
//

import Foundation
import FHKDomain
import FLibInjections
import FHKCore
import FLibUtils

public extension FHKRewardRepository {
    
    static var live: Self {
        let cache = RewardLiveCached()
        var rewardsRepository = Self()
        let emailParent = inject.fhkConfiguration.parentMail() ?? ""
        
        /// Create a new reward by parent
        rewardsRepository.createParentReward = { params throws(FHKAppError) in
            let responseDto: FHKRewardParentResponseDto = try await FHKAPI.Builder()
                .setPath(.rewardsParent)
                .setBody(body: params.toDto())
                .setMethod(.POST)
                .build()
                .execute()
            
            return responseDto.toDomain()
        }
        
        /// Get all reward's parent
        rewardsRepository.fetchParentRewards = { forceRefresh throws(FHKAppError) in
            if let cachedList = await cache.getRewardsParentCache(forceRefresh: forceRefresh) {
                Logger.info("📦 Return Rewards list cached")
                return cachedList
            }
            
            Logger.info("🌐 Getting Rewards list from backend")
            let responseDto: [FHKRewardParentResponseDto] = try await FHKAPI.Builder()
                .set(urlParam: "email_parent", value: emailParent)
                .setPath(.rewardsParent)
                .setMethod(.GET)
                .build()
                .execute()
            
            await cache.setRewardsParentCache(responseDto.map { $0.toDomain() })
            return responseDto.map { $0.toDomain() }
        }
        
        rewardsRepository.changeMemberReward = { params throws(FHKAppError) in
            let responseDto: FHKRewardChangeResponseDto = try await FHKAPI.Builder()
                .setPath(.collectRewardMember)
                .setBody(body: params.toDto())
                .setMethod(.POST)
                .build()
                .execute()
            
            return responseDto.toDomain()
        }
        
        
        rewardsRepository.clearCache = {
            await cache.clearCache()
        }
        
        return rewardsRepository
    }
}

private final actor RewardLiveCached {
    private var rewardsCache: CachedData<[FHKRewardParentEntity]>?
    
    func getRewardsParentCache(forceRefresh: Bool) async -> [FHKRewardParentEntity]? {
        guard !forceRefresh, let cache = rewardsCache, await !cache.isExpired() else {
            return nil
        }
        return cache.content
    }
    
    func setRewardsParentCache(_ list: [FHKRewardParentEntity]) {
        self.rewardsCache = CachedData(content: list)
    }
    
    func clearCache() async {
        self.rewardsCache = nil
    }
    
}
