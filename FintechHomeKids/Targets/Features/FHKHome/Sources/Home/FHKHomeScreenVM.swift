//
//  FHKHomeScreenVM.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 6/9/26.
//

import Foundation
import Observation
import FHKCore
import FHKDomain
import FHKDesignSystem
import FLibInjections

@Observable
final class FHKHomeScreenVM: FHKCore.ViewModel {
    var viewState: FHKHomeViewState = .init()
    
    // Properties Injection
    private var fhkHomeRepository: FHKHomeRepository {
        inject.fhkHomeRepository
    }
    
    private var fhkGoalsRepository: FHKGoalRepository {
        inject.fhkGoalsRepository
    }
    
    private var fhkConfiguration: FHKConfiguration {
        inject.fhkConfiguration
    }
    
    public var fhkToast: FHKToast {
        inject.fhkToast
    }
    
    public var fhkCameraPermission: FHKPermission {
        inject.fhkCameraPermission
    }
    
    
    // Other Properties
    public var familyMembersList: [FHKFamilyMemberEntity] = []
    public var rewardsCollectedList: [FHKRewardCollectedEntity] = []
    public var goalMemberList: [FHKGoalMemberEntity] = []
    
    
    public init() {}
    
    enum Action: Equatable {
        case fetchMemberFamily(force: Bool = false)
        case fetchRewardsCollected(force: Bool = false)
        case fetchMemberGoals(force: Bool = false)
        case fetchInformationMenu
    }
    
    @MainActor
    func action(_ action: Action) async {
        switch action {
        case .fetchMemberFamily(let isRefresh):
            await fetchMemberFamily(isRefresh: isRefresh)
            
        case .fetchRewardsCollected(let isRefresh):
            await fetchRewardsCollected(isRefresh: isRefresh)
            
        case .fetchMemberGoals(let isRefresh):
            await fetchGoalMember(isRefresh: isRefresh)
            
        case .fetchInformationMenu:
            await fetchMenuBotomHome()
        }
    }
    
    func getNameMember(member: FHKFamilyMemberEntity) -> String {
        member.memberName
    }
    
    func getAvatarMember(member: FHKFamilyMemberEntity) -> String {
        member.avatarName
    }
    
    func getId(member: FHKFamilyMemberEntity) -> UUID {
        member.identificationUUID
    }
    
    func getListGoalForMember(memberId: UUID) -> [FHKGoalMemberEntity] {
        goalMemberList.filter {$0.memberId == memberId}
    }
    
    func getListRewardForMember(memberId: UUID) -> [FHKRewardCollectedEntity] {
        rewardsCollectedList.filter {$0.member.identificationUUID == memberId}
    }
}

private extension FHKHomeScreenVM {
    
    func fetchMemberFamily(isRefresh: Bool) async {
        viewState.familyState = .skeleton
        
        do {
            let members = try await fhkHomeRepository.fetchMembers(isRefresh)
            familyMembersList = members
            viewState.familyState = .loaded
        } catch {
            viewState.familyState = .error(viewState.titleMembersUnavailable)
            showNotificationError(msn: viewState.errorFetchMembers)
        }
    }
    
    func fetchRewardsCollected(isRefresh: Bool) async {
        viewState.rewardsState = .skeleton
        do {
            let rewardsCollected = try await fhkHomeRepository.fetchRewardCollected(isRefresh)
            rewardsCollectedList = rewardsCollected
            viewState.rewardsState = .loaded
        } catch {
            viewState.rewardsState = .error(viewState.titleRewardsUnavailable)
            showNotificationError(msn: viewState.errorRewardCollect)
        }
    }
    
    func fetchGoalMember(isRefresh: Bool) async {
        viewState.goalMemberState = .skeleton
        do {
            let goalMember = try await fhkGoalsRepository.fetchGoalMemberFamily(viewState.parentEmail, isRefresh)
            goalMemberList = goalMember
            viewState.goalMemberState = .loaded
        } catch {
            viewState.goalMemberState = .error(viewState.titleGoalUnavailable)
            showNotificationError(msn: viewState.msnErrorFetchGoalList)
        }
    }
    
    func fetchMenuBotomHome() async {
        let menus = fhkConfiguration.menuHomeItems()
        viewState.settingMenuOption(items: menus)
    }
    
    func showNotificationError(msn: String) {
        fhkToast.show(FHKToastInfo(
            type: .error,
            message: msn,
            hasIcon: true)
        )
    }
}
