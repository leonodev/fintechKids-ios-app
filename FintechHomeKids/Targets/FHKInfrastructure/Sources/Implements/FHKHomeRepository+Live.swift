//
//  FHKHomeRepository+Live.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 6/9/26.
//

import Foundation
import FHKDomain
import FHKCore
import FLibInjections
import FLibUtils

public extension FHKHomeRepository {
    
    static var live: Self {
        let cache = HomeLiveCached()
        var repository = Self()
        let emailParent = inject.fhkConfiguration.parentMail() ?? ""
        
        repository.fetchMembers = { forceRefresh throws(FHKAppError) in
            // first ckeck if exist data in cache
            if let cachedList = await cache.getValidMembersCache(forceRefresh: forceRefresh) {
                Logger.info("📦 Return Members list cached")
                return cachedList
            }
            
            Logger.info("🌐 Getting Members list from backend")
            let responseDto: [FHKRegisterMemberResponseDto] = try await FHKAPI.Builder()
                .setPath(.members)
                .set(urlParam: "email_parent", value: emailParent)
                .setMethod(.GET)
                .build()
                .execute()
            
            await cache.setMembersCache(responseDto.map { $0.toDomain() })
            return responseDto.map { $0.toDomain() }
        }
        
        repository.fetchMemberById = { memberId throws(FHKAppError) in
            if let member = await cache.getMember(by: memberId) {
                Logger.info("📦 Member found in local cache: \(memberId)")
                return member
            }
            
            Logger.warning("⚠️ Member not found in local cache: \(memberId)")
            return nil
        }

        repository.fetchRewardCollected = { forceRefresh throws(FHKAppError) in
            // first ckeck if exist data in cache
            if let cachedList = await cache.getValidRewardsCache(forceRefresh: forceRefresh) {
                Logger.info("📦 Return Reward Collected list cached")
                return cachedList
            }
            
            Logger.info("🌐 Getting Reward Collected list from backend")
            let responseDto: [FHKMemberRewardCollectedResponseDto] = try await FHKAPI.Builder()
                .setPath(.rewards)
                .set(urlParam: "email_parent", value: emailParent)
                .setMethod(.GET)
                .build()
                .execute()
            
            
            await cache.setRewardsCache(responseDto.map { $0.toDomain() })
            return responseDto.map { $0.toDomain() }
        }
        
        return repository
    }
}

private final actor HomeLiveCached {
    var membersCache: CachedData<[FHKRegistersMemberEntity]>?
    var rewardCollectedCache: CachedData<[FHKRewardCollectedEntity]>?
    
    func getValidMembersCache(forceRefresh: Bool) async -> [FHKRegistersMemberEntity]? {
        guard !forceRefresh, let cache = membersCache, await !cache.isExpired() else {
            return nil
        }
        return cache.content
    }
    
    func setMembersCache(_ list: [FHKRegistersMemberEntity]) {
        self.membersCache = CachedData(content: list)
    }
    
    func getValidRewardsCache(forceRefresh: Bool) async -> [FHKRewardCollectedEntity]? {
        guard !forceRefresh, let cache = rewardCollectedCache, await !cache.isExpired() else {
            return nil
        }
        return cache.content
    }
    
    func setRewardsCache(_ list: [FHKRewardCollectedEntity]) {
        self.rewardCollectedCache = CachedData(content: list)
    }
    
    func getMember(by identificationUUID: UUID) -> FHKRegistersMemberEntity? {
        membersCache?.content.first(where: { $0.identificationUUID == identificationUUID })
    }
}
