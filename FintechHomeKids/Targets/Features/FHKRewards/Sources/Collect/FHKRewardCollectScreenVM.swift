//
//  FHKRewardCollectScreenVM.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 26/9/26.
//

import Foundation
import Observation
import FHKCore
import FLibInjections
import FHKDomain
import FLibUtils

@Observable
final class FHKRewardCollectScreenVM: FHKCore.ViewModel {
    var viewState: FHKRewardCollectViewState = .init()
    
    private var isExchangingReward: Bool = false
    
    public struct RedeemRewardSelection: Sendable, Equatable {
        public let id: Int
        public let name: String
        public let timeRequired: String
        public let coinsRequired: Int
        
        public init(reward: FHKRewardParentEntity) {
            self.id = reward.id
            self.name = reward.name
            self.timeRequired = reward.timeRequiered
            self.coinsRequired = reward.coinsRequiered
        }
    }
    
    // Properties injected
    private var fhkBalanceRepository: FHKBalanceRepository {
        inject.fhkBalanceRepository
    }
    
    private var fhkGoalsRepository: FHKGoalRepository {
        inject.fhkGoalsRepository
    }
    
    private var fhkRewardsRepository: FHKRewardRepository {
        inject.fhkRewardRepository
    }
    
    private var fhkProfileRepository: FHKProfileRepository {
        inject.fhkProfileRepository
    }
    
    private var fhkConfiguration: FHKConfiguration {
        inject.fhkConfiguration
    }
    
    private var fhkAnalitycs: FHKAnalytics {
        inject.fhkAnalitycs
    }
    
    public var fhkModal: FHKModal {
        inject.fhkModal
    }
    
    public var fhkToast: FHKToast {
        inject.fhkToast
    }
    
    public var parentMail: String? {
        fhkConfiguration.parentMail()
    }
 
    public enum Action: Equatable {
        case loadRewardExchangeData(memberId: UUID, force: Bool = false)
        case redeemReward(selection: RedeemRewardSelection, prepareParams: FHKRewardPrepareChangeParams)
        case switchToSendToSavings
        case fetchParentGoals(force: Bool = false)
        case fetchMemberUniqueGoals(memberId: UUID, force: Bool = false)
        case fetchBalance(memberId: UUID)
        case fetchRewards(force: Bool = false)
        case updateBalance(params: FHKUpdateBalanceParams)
        case filterGoals(params: FHKRewardPrepareChangeParams)
        case exchangeByReward(params: FHKRewardChangeParams)
        case createMemberGoal(params: FHKGoalMemberParams)
        case updateMemberGoal(goalId: Int, params: FHKUpdateGoalMemberParams)
    }
    
    @MainActor
    public func action(_ action: Action) async {
        switch action {
            
        case .loadRewardExchangeData(let memberId, let force):
            await loadRewardExchangeData(memberId: memberId, force: force)
            
        case .redeemReward(let selection, let prepareParams):
            await redeemReward(selection: selection, prepareParams: prepareParams)
            
        case .switchToSendToSavings:
            switchToSendToSavings()
            
        case .fetchBalance(let memberId):
            await fetchBalance(memberId: memberId)
            
        case .fetchParentGoals(let force):
            await fetchGoalParent(force: force)
            
        case .fetchMemberUniqueGoals(let memberId, let force):
            await fetchGoalUniqueMember(memberId: memberId, force: force)
            
        case .fetchRewards(let force):
            await fetchRewards(force: force)
            
        case .updateBalance(let balance):
            await updateBalanceMember(params: balance)
            
        case .exchangeByReward(let params):
            await exchangeByReward(params: params)
            
        case .filterGoals(let params):
            await filterGoals(params: params)
            
        case .createMemberGoal(let params):
            await createMemberGoal(params: params)
            
        case .updateMemberGoal(let goalId, let params):
            await updateMemberGoal(goalId: goalId, params: params)
        }
    }
}

private extension FHKRewardCollectScreenVM {
    
    func loadRewardExchangeData(memberId: UUID, force: Bool) async {
        viewState.collectState = .loading
        viewState.msnUserError = ""
        viewState.isSessionExpired = false
        
        do {
            let balance = try await fhkBalanceRepository.fetchBalance(memberId)
            let rewards = try await fhkRewardsRepository.fetchParentRewards(force)
            viewState.balance = balance
            viewState.rewardCollectList = rewards
            viewState.collectState = .loaded
        } catch let appError {
            await handleCollectError(appError)
        }
    }
    
    func switchToSendToSavings() {
        viewState.activeDestinationOverride = .sendToSavings
        viewState.msnUserError = ""
        if viewState.collectState != .loaded {
            viewState.collectState = .loaded
        }
    }
    
    func redeemReward(
        selection: RedeemRewardSelection,
        prepareParams: FHKRewardPrepareChangeParams
    ) async {
        guard !isExchangingReward else { return }
        
        isExchangingReward = true
        viewState.isSubmitting = true
        viewState.msnUserError = ""
        viewState.isSessionExpired = false
        viewState.collectState = .loading
        defer {
            isExchangingReward = false
            viewState.isSubmitting = false
        }
        
        let claimedValue = viewState.rewardCostFormatted(
            coinsRequired: selection.coinsRequired,
            timeRequired: selection.timeRequired,
            workType: prepareParams.workType
        )
        let resolvedParentEmail = !prepareParams.parentEmail.isEmpty
            ? prepareParams.parentEmail
            : (parentMail ?? "")
        
        let changeParams = FHKRewardChangeParams(
            memberId: prepareParams.memberId,
            parentEmail: resolvedParentEmail,
            taskId: prepareParams.task.id,
            rewardId: selection.id,
            nameReward: selection.name,
            claimedValue: claimedValue,
            state: "PENDING"
        )
        
        let newCoins: Int
        let newTime: String
        switch prepareParams.workType {
        case .coins:
            newCoins = viewState.remainingCoinsAfterRedeem(
                coinsRequired: selection.coinsRequired,
                collectModel: prepareParams
            )
            newTime = viewState.normalizedTimeString(viewState.balance?.timeObtained)
            
        case .time:
            newCoins = viewState.balance?.coinsObtained ?? 0
            let remainingHours = viewState.remainingHoursAfterRedeem(
                timeRequired: selection.timeRequired,
                collectModel: prepareParams
            )
            newTime = "\(remainingHours) hours"
        }
        
        let balanceUpdateParams = FHKUpdateBalanceParams(
            memberID: prepareParams.memberId,
            coinsObtained: newCoins,
            timeObtained: newTime
        )
        
        do {
            let ticketEntity = try await fhkRewardsRepository.changeMemberReward(changeParams)
            let updatedBalance = try await fhkBalanceRepository.updateBalance(
                prepareParams.memberId,
                balanceUpdateParams
            )
            viewState.balance = updatedBalance
            viewState.goldenTicket = ticketEntity
            viewState.collectState = .finish(result: .success)
        } catch let appError {
            await handleCollectError(appError)
        }
    }
    
    func fetchBalance(memberId: UUID) async {
        do {
            viewState.collectState = .loading
            
            let balance = try await fhkBalanceRepository.fetchBalance(memberId)
            viewState.balance = balance
            viewState.collectState = .loaded
        } catch let appError {
            await handleCollectError(appError)
        }
    }
    
    func fetchGoalParent(force: Bool) async {
        do {
            viewState.collectState = .loading
            let goalParentList = try await fhkGoalsRepository.fetchParentGoals(force)
            viewState.goalParentList = goalParentList
            viewState.collectState = .loaded
        } catch let appError {
            await handleCollectError(appError)
        }
    }
    
    func fetchGoalUniqueMember(memberId: UUID, force: Bool) async {
        do {
            viewState.collectState = .loading
            let goalMemberList = try await fhkGoalsRepository.fetchUniqueMemberGoal(memberId, force)
            viewState.goalMemberList = goalMemberList
            viewState.collectState = .loaded
        } catch let appError {
            await handleCollectError(appError)
        }
    }
    
    func fetchRewards(force: Bool) async {
        do {
            viewState.collectState = .loading
            viewState.msnUserError = ""
            let rewards = try await fhkRewardsRepository.fetchParentRewards(force)
            viewState.rewardCollectList = rewards
            viewState.collectState = .loaded
        } catch let appError {
            await handleCollectError(appError)
        }
    }
    
    func isSessionExpiredError(_ error: FHKAppError) -> Bool {
        switch error {
        case .unauthorized,
             .apiError(statusCode: 401, _),
             .backend(.invalidOrExpiredToken, _),
             .backend(.invalidRefreshToken, _):
            return true
        default:
            return false
        }
    }
    
    func resolveLocalizedErrorMessage(for error: FHKAppError) -> String {
        let key = error.msnLocalizedKey
        let resolved = key.localized
        if resolved.isEmpty || resolved == key {
            return viewState.msnUpdateBalanceFail
        }
        return resolved.capitalizingFirstLetter()
    }
    
    func informateError(_ error: FHKAppError) {
        // We only send to Firebase if the error is configured to be reported.
        if error.isShouldTrack {
            fhkAnalitycs.track(.error(.init(from: error)))
        }
        
        // We show the user the localized message (UX)
        viewState.msnUserError = resolveLocalizedErrorMessage(for: error)
        
        // We print the full details to the console (Debug)
        Logger.error(error.logMessage)
    }
    
    func handleCollectError(_ appError: FHKAppError) async {
        if appError == .cancelled { return }
        
        informateError(appError)
        
        if isSessionExpiredError(appError) {
            viewState.isSessionExpired = true
            try? fhkProfileRepository.clearTokens()
            try? fhkConfiguration.deleteTokens()
            await fhkRewardsRepository.clearCache()
        }
        
        viewState.collectState = .finish(result: .error)
    }
}

private extension FHKRewardCollectScreenVM {
    
    func filterGoals(params: FHKRewardPrepareChangeParams) async {
        var goalFiltered: [FHKGoalParentEntity] = []

        if params.workType == .coins {
            goalFiltered = viewState.goalParentList.applyFilteredGoalsWithCoins
        } else {
            goalFiltered = viewState.goalParentList.applyFilteredGoalsWithTime
        }
        
        viewState.goalParentList = goalFiltered
    }
    
    func updateBalanceMember(params: FHKUpdateBalanceParams) async {
        viewState.collectState = .loading
        do {
            let _ = try await fhkBalanceRepository.updateBalance(params.memberID, params)
            await fetchBalance(memberId: params.memberID)
            viewState.collectState = .finish(result: .success)
        } catch let appError {
            await handleCollectError(appError)
        }
    }
    
    func exchangeByReward(params: FHKRewardChangeParams) async {
        viewState.collectState = .loading

        do {
            let ticketEntity = try await fhkRewardsRepository.changeMemberReward(params)
            viewState.goldenTicket = ticketEntity
            viewState.collectState = .finish(result: .success)
        } catch let appError {
            await handleCollectError(appError)
        }
    }
    
    func createMemberGoal(params: FHKGoalMemberParams) async {
        viewState.collectState = .loading
        
        do {
            let _ = try await fhkGoalsRepository.createMemberGoal(params)
            viewState.collectState = .finish(result: .success)
        } catch let appError {
            await handleCollectError(appError)
        }
    }
    
    
    func updateMemberGoal(goalId: Int, params: FHKUpdateGoalMemberParams) async {
        viewState.collectState = .loading
        
        do {
            let _ = try await fhkGoalsRepository.updateMemberGoal(goalId, params)
            viewState.collectState = .finish(result: .success)
        } catch let appError {
            await handleCollectError(appError)
        }
    }
}

extension Array where Element == FHKGoalParentEntity {
    var applyFilteredGoalsWithCoins: [FHKGoalParentEntity] {
        self.filter { $0.measureType == FHKWorkType.coins.value && $0.status == .active }
    }
}

extension Array where Element == FHKGoalParentEntity {
    var applyFilteredGoalsWithTime: [FHKGoalParentEntity] {
        self.filter { $0.measureType.isTimeUnit && $0.status == .active }
    }
}
