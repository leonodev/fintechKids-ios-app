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
        case fetchParentGoals(force: Bool = false)
        case fetchMemberUniqueGoals(memberId: UUID, force: Bool = false)
        case fetchBalance(memberId: UUID)
        case fetchRewards(force: Bool = false)
        case updateBalance(params: FHKUpdateBalanceParams)
        
        
        
        case filterGoals(params: FHKRewardPrepareChangeParams)
        case excangeByReward(params: FHKRewardChangeParams)
        case upsertMemberGoal(goalMember: FHKGoalMemberEntity)
        case proccessRemainingBalance(FHKBalanceRemainingEntity)
    }
    
    @MainActor
    public func action(_ action: Action) async {
        switch action {
            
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
            
        case .excangeByReward(let params):
            await exchangeByReward(params: params)
            
            
            
            
            
            
        case .filterGoals(let params):
            await filterGoals(params: params)
            
        case .upsertMemberGoal(let goalMember):
            //await upsertMemberGoal(goalMember: goalMember)
            break
            
        case .proccessRemainingBalance(let remainingBalance):
            //await proccessRemainingBalance(balanceRemaining: remainingBalance)
            break
        }
    }
    
    public func getCoinsValueUpdated(coinsGranted: Int) -> Int {
        let coinsCurrent = viewState.balance?.coinsObtained ?? 0
        return coinsCurrent + coinsGranted
    }
    
    public func getTimeValueUpdated(timeGranted: String) -> String {
        let hoursCurrent = (viewState.balance?.timeObtained ?? "0").asHours
        let totalHours = hoursCurrent + timeGranted.asHours
        return "\(totalHours) hours"
    }
    
    
//    func getGoalMemberEntity(goal: FHKGoalParentEntity, member: FHKMemberEntity, collect: FHKRewardCollectedEntity) -> FHKGoalMemberEntity? {
//        guard let emailParent = fhkConfiguration.parentMail(), let goalID = goal.id else {
//            displayNotification(message: viewState.msnCreateGoalMemberDataUncompleted)
//            return nil
//        }
//        
//        return FHKGoalEntity(id: 0,
//                             createdAt: "",
//                             goalId:1,
//                             memberId: UUID(),
//                             rewardsSystemType: "",
//                             rewardsSystemValue: 3,
//                             accumulatedValue: 4,
//                             parentEmail: "",
//                             name: "",
//                             parentId: 5,
//                             updatedAt: "String"
//        )
//    }
}

private extension FHKRewardCollectScreenVM {
    
    // get value by send to member goal
//    func getAccumulatedValue(goal: FHKGoalMemberEntity, collectReward: FHKRewardReceivedEntity) -> Int {
//        let valueTask = viewState.getValueTask(type: collectReward.rewardType, task: collectReward.task)
//        
//        if valueTask >= goal.value {
//            return goal.value
//        } else {
//            return valueTask
//        }
//    }
    
    func fetchBalance(memberId: UUID) async {
        do {
            viewState.collectState = .loading
            
            let balance = try await fhkBalanceRepository.fetchBalance(memberId)
            viewState.balance = balance
            viewState.collectState = .loaded
        } catch let appError {
            // If the Task was cancelled when the view was closed, we exit silently.
            if appError == .cancelled { return }
            
            viewState.collectState = .finish(result: .error)
            informateError(appError)
            
            // If you want to react to a specific case from the backend:
            if case .backend(.recoveryCodeExpired, _) = appError {/* Here */}
        }
    }
    
    func fetchGoalParent(force: Bool) async {
        do {
            viewState.collectState = .loading
            let goalParentList = try await fhkGoalsRepository.fetchParentGoals(force)
            viewState.goalParentList = goalParentList
            viewState.collectState = .loaded
        } catch let appError {
            // If the Task was cancelled when the view was closed, we exit silently.
            if appError == .cancelled { return }
            
            viewState.collectState = .finish(result: .error)
            informateError(appError)
            
            // If you want to react to a specific case from the backend:
            if case .backend(.recoveryCodeExpired, _) = appError {/* Here */}
        }
    }
    
    func fetchGoalUniqueMember(memberId: UUID, force: Bool) async {
        do {
            viewState.collectState = .loading
            let goalMemberList = try await fhkGoalsRepository.fetchUniqueMemberGoal(memberId, force)
            viewState.goalMemberList = goalMemberList
            viewState.collectState = .loaded
        } catch let appError {
            // If the Task was cancelled when the view was closed, we exit silently.
            if appError == .cancelled { return }
            
            viewState.collectState = .finish(result: .error)
            informateError(appError)
            
            // If you want to react to a specific case from the backend:
            if case .backend(.recoveryCodeExpired, _) = appError {/* Here */}
        }
    }
    
    func fetchRewards(force: Bool) async {
        do {
            viewState.collectState = .loading
            let rewards = try await fhkRewardsRepository.fetchParentRewards(force)
            viewState.rewardCollectList = rewards
            viewState.collectState = .loaded
        } catch let appError {
            // If the Task was cancelled when the view was closed, we exit silently.
            if appError == .cancelled { return }
            
            viewState.collectState = .finish(result: .error)
            informateError(appError)
            
            // If you want to react to a specific case from the backend:
            if case .backend(.recoveryCodeExpired, _) = appError {/* Here */}
        }
    }
    
    func informateError(_ error: any FHKError) {
        // We only send to Firebase if the error is configured to be reported.
        if error.isShouldTrack {
            fhkAnalitycs.track(.error(.init(from: error)))
        }
        
        // We show the user the localized message (UX)
        viewState.msnUserError = error.msnLocalizedKey.localized
        
        // We print the full details to the console (Debug)
        Logger.error(error.logMessage)
    }
    
}

private extension FHKRewardCollectScreenVM {
    
    func filterGoals(params: FHKRewardPrepareChangeParams) async {
//        var goalFiltered: [FHKGoalMemberEntity] = []
//        viewState.goalList = viewState.goalList
//        
//        if model.rewardType == .coins {
//            goalFiltered = viewState.goalList.filteredGoalsWithCoins(lessThan: model.task.coinsGranted)
//        } else {
//            let timeValue = model.task.timeGranted.asHours
//            goalFiltered = viewState.goalList.filteredGoalsWithTime(lessThan: timeValue)
//        }
//        
//        viewState.goalList = goalFiltered
        
    }
    
    func updateBalanceMember(params: FHKUpdateBalanceParams) async {
        viewState.collectState = .loading
        do {
            let _ = try await fhkBalanceRepository.updateBalance(params.memberID, params)
            await fetchBalance(memberId: params.memberID)
            viewState.collectState = .finish(result: .success)
        } catch {
            handleBalanceError(error)
        }
    }
    
    func exchangeByReward(params: FHKRewardChangeParams) async {
//        viewState.collectState = .loading
//        do {
//            fhkRewardsRepository.changeMemberReward
//            try await fhkBalanceRepository.sendGoldenTicket(ticketData)
//            viewState.goldenTicket = FHKGoldenTicketEntity(
//                recipientName: ticketData.recipientName,
//                taskDescription: ticketData.taskDescription,
//                reward: ticketData.reward,
//                ticketCode: Utils.numberBarCode)
//            viewState.collectState = .finish(result: .success)
//        } catch {
//            handleBalanceError(error)
//        }
    }
    
//    func upsertMemberGoal(goalMember: FHKGoalEntity) async {
//        viewState.collectState = .loading
//        
//        do {
//            try await fhkGoalsRepository.createGoalMember(goalMember)
//            viewState.collectState = .finish(result: .success)
//        } catch {
//            handleBalanceError(error)
//        }
//    }
    
//    func proccessRemainingBalance(balanceRemaining: FHKBalanceRemainingEntity) async {
//        let valueTask = viewState.getValueTask(type: balanceRemaining.collectReward.rewardType, task: balanceRemaining.collectReward.task)
//        
//        // if has reward remaining
//        if valueTask > balanceRemaining.goal.value {
//            switch balanceRemaining.collectReward.rewardType {
//            case .coins:
//                let balanceKidsCoins = FHKBalanceKidsCoinsEntity(
//                    memberId: balanceRemaining.memberId,
//                    coinsObtained: balanceRemaining.collectReward.task.coinsGranted)
//                await updateBalanceCoinsMember(balance: balanceKidsCoins)
//                
//            case .time:
//                let timeValueGranted = balanceRemaining.collectReward.task.timeGranted.asHours - balanceRemaining.goal.value
//                let timeMeasureGranted = viewState.getDescriptionType(type: balanceRemaining.collectReward.rewardType)
//                let valueToUpdate = "\(timeValueGranted) \(timeMeasureGranted)"
//                
//                let balanceTime = FHKBalanceTimeEntity(memberId: balanceRemaining.memberId, timeObtained: valueToUpdate)
//                await updateBalanceTimeMember(balance: balanceTime)
//            }
//        } else {
//            Logger.info("unnecessary Update Remaining Balance")
//        }
//    }
    
    func displayNotification(message: String, type: ToastType = .warning) {
        fhkToast.show(viewState.toastInfo(msn: message, type: type))
    }
    
    private func handleBalanceError(_ error: Error) {
        //informateError(FHKRewardError.fetchBalanceFailed)
        viewState.collectState = .finish(result: .error)
    }
}

//extension Array where Element == FHKGoalMemberEntity {
//    func filteredGoalsWithCoins(lessThan min: Int) -> [FHKGoalMemberEntity] {
//        self.filter { $0.measureType == FHKWorkType.coins.value /*&& $0.value >= min*/ }
//    }
//}
//
//extension Array where Element == FHKGoalMemberEntity {
//    func filteredGoalsWithTime(lessThan limit: Int) -> [FHKGoalMemberEntity] {
//        self.filter { $0.measureType.isTimeUnit /*&& limit >=  $0.value*/ }
//    }
//}
