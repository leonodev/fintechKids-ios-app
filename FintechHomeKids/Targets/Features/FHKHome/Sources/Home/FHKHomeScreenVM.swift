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
    public var familyMembersList: [FHKRegistersMemberEntity] = []
    public var rewardsCollectedMemberList: [FHKRewardCollectedEntity] = []
    public var goalMemberList: [FHKGoalMemberEntity] = []
    
    
    public init() {}
    
    enum Action: Equatable {
        case fetchMembers(force: Bool = false)
        case fetchRewardsCollectedMember(force: Bool = false)
        case fetchGoalsMember(force: Bool = false)
        case fetchInformationMenu
    }
    
    @MainActor
    func action(_ action: Action) async {
        switch action {
        case .fetchMembers(let isRefresh):
            await fetchMembersFamily(isRefresh: isRefresh)
            
        case .fetchRewardsCollectedMember(let isRefresh):
            await fetchRewardsCollectedMember(isRefresh: isRefresh)
            
        case .fetchGoalsMember(let isRefresh):
            await fetchGoalsMember(isRefresh: isRefresh)
            
        case .fetchInformationMenu:
            await fetchMenuBotomHome()
        }
    }
    
    func getNameMember(member: FHKRegistersMemberEntity) -> String {
        member.memberName
    }
    
    func getAvatarMember(member: FHKRegistersMemberEntity) -> String {
        member.avatarName
    }
    
    func getId(member: FHKRegistersMemberEntity) -> UUID {
        member.identificationUUID
    }
    
    func getListGoalForMember(memberId: UUID) -> [FHKGoalMemberEntity] {
        goalMemberList.filter {$0.memberId == memberId}
    }
    
    func getListRewardForMember(memberId: UUID) -> [FHKRewardCollectedEntity] {
        rewardsCollectedMemberList.filter {$0.member.identificationUUID == memberId}
    }
    
    func isContentDataFamilyEmpty() async {
        if familyMembersList.isEmpty && rewardsCollectedMemberList.isEmpty && goalMemberList.isEmpty {
            viewState.isContentDataFamilyEmpty = true
        } else {
            viewState.isContentDataFamilyEmpty = false
        }   
    }
}

private extension FHKHomeScreenVM {
    
    func fetchMembersFamily(isRefresh: Bool) async {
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
    
    func fetchRewardsCollectedMember(isRefresh: Bool) async {
        viewState.rewardsState = .skeleton
        do {
            let rewardsCollected = try await fhkHomeRepository.fetchRewardCollected(isRefresh)
            rewardsCollectedMemberList = rewardsCollected
            viewState.rewardsState = .loaded
        } catch {
            viewState.rewardsState = .error(viewState.titleRewardsUnavailable)
            showNotificationError(msn: viewState.errorRewardCollect)
        }
    }
    
    func fetchGoalsMember(isRefresh: Bool) async {
        viewState.goalsState = .skeleton
        do {
            let goalsMember = try await fhkGoalsRepository.fetchMemberGoals(isRefresh)
            goalMemberList = goalsMember
            viewState.goalsState = .loaded
        } catch {
            viewState.goalsState = .error(viewState.titleGoalUnavailable)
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
