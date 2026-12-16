//
//  FHKRewardCollectViewState.swift
//  FHKRewards
//
//  Created by Fredy Leon on 26/9/26.
//

import Foundation
import SwiftUI
import FHKDesignSystem
import FHKDomain
import FHKCore
import FLibUtils

@MainActor
public struct FHKRewardCollectViewState {
    
    public func effectiveDestination(for collectModel: FHKRewardPrepareChangeParams) -> FHKRewardDestinationType {
        activeDestinationOverride ?? collectModel.destinationType
    }
    
    public func effectiveParams(for collectModel: FHKRewardPrepareChangeParams) -> FHKRewardPrepareChangeParams {
        let resolvedDestination = effectiveDestination(for: collectModel)
        guard resolvedDestination != collectModel.destinationType else {
            return collectModel
        }
        return FHKRewardPrepareChangeParams(
            memberId: collectModel.memberId,
            parentEmail: collectModel.parentEmail,
            task: collectModel.task,
            workType: collectModel.workType,
            destinationType: resolvedDestination
        )
    }
    
    public func convertToHours(_ timeText: String) -> Int {
        let normalized = timeText.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        if normalized.contains("mese") {
            let numericValue = Int(normalized.filter { $0.isNumber }) ?? 0
            return numericValue * 720
        }
        return timeText.asHours
    }
    
    public func normalizedTimeString(_ timeText: String?) -> String {
        let trimmed = (timeText ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "0 hours" : trimmed
    }
    
    public func totalAvailableCoins(for collectModel: FHKRewardPrepareChangeParams) -> Int {
        (balance?.coinsObtained ?? 0) + collectModel.task.coinsGranted
    }
    
    public func totalAvailableHours(for collectModel: FHKRewardPrepareChangeParams) -> Int {
        convertToHours(balance?.timeObtained ?? "0") + convertToHours(collectModel.task.timeGranted)
    }
    
    public func availableRewards(for collectModel: FHKRewardPrepareChangeParams) -> [FHKRewardParentEntity] {
        switch collectModel.workType {
        case .coins:
            let availableCoins = totalAvailableCoins(for: collectModel)
            return rewardCollectList.filter { $0.coinsRequiered <= availableCoins }
            
        case .time:
            let availableHours = totalAvailableHours(for: collectModel)
            return rewardCollectList.filter { convertToHours($0.timeRequiered) <= availableHours }
        }
    }
    
    public func remainingCoinsAfterRedeem(
        coinsRequired: Int,
        collectModel: FHKRewardPrepareChangeParams
    ) -> Int {
        max(0, totalAvailableCoins(for: collectModel) - coinsRequired)
    }
    
    public func remainingCoinsAfterRedeem(
        reward: FHKRewardParentEntity,
        collectModel: FHKRewardPrepareChangeParams
    ) -> Int {
        remainingCoinsAfterRedeem(coinsRequired: reward.coinsRequiered, collectModel: collectModel)
    }
    
    public func remainingHoursAfterRedeem(
        timeRequired: String,
        collectModel: FHKRewardPrepareChangeParams
    ) -> Int {
        max(0, totalAvailableHours(for: collectModel) - convertToHours(timeRequired))
    }
    
    public func remainingHoursAfterRedeem(
        reward: FHKRewardParentEntity,
        collectModel: FHKRewardPrepareChangeParams
    ) -> Int {
        remainingHoursAfterRedeem(timeRequired: reward.timeRequiered, collectModel: collectModel)
    }
    
    public func rewardCostFormatted(
        coinsRequired: Int,
        timeRequired: String,
        workType: FHKWorkType
    ) -> String {
        switch workType {
        case .coins:
            return "\(coinsRequired) KidsCoins"
        case .time:
            return timeRequired
        }
    }
    
    public func rewardCostFormatted(reward: FHKRewardParentEntity, workType: FHKWorkType) -> String {
        rewardCostFormatted(
            coinsRequired: reward.coinsRequiered,
            timeRequired: reward.timeRequiered,
            workType: workType
        )
    }
    
    public func remainingBalanceFormatted(
        reward: FHKRewardParentEntity,
        collectModel: FHKRewardPrepareChangeParams
    ) -> String {
        switch collectModel.workType {
        case .coins:
            return "\(remainingCoinsAfterRedeem(reward: reward, collectModel: collectModel)) KidsCoins"
        case .time:
            let remainingHours = remainingHoursAfterRedeem(reward: reward, collectModel: collectModel)
            return "\(remainingHours) \(getDescriptionType(type: .time))"
        }
    }
    
    public func msnConfirmExchangeReward(
        reward: FHKRewardParentEntity,
        collectModel: FHKRewardPrepareChangeParams
    ) -> String {
        let costText = rewardCostFormatted(reward: reward, workType: collectModel.workType)
        let rewardName = reward.name.uppercased()
        let remainingNumericValue: Int
        switch collectModel.workType {
        case .coins:
            remainingNumericValue = remainingCoinsAfterRedeem(reward: reward, collectModel: collectModel)
        case .time:
            remainingNumericValue = remainingHoursAfterRedeem(reward: reward, collectModel: collectModel)
        }
        
        if remainingNumericValue > 0 {
            let remainingText = remainingBalanceFormatted(reward: reward, collectModel: collectModel)
            return String(format: "msn_confirm_exchange_reward".localized, costText, rewardName, remainingText)
        }
        return String(format: "msn_confirm_exchange_reward_no_remaining".localized, costText, rewardName)
    }
    
    public func getTitleTypeReceive(collectModel: FHKRewardPrepareChangeParams) -> String {
        let destination = effectiveDestination(for: collectModel)
        
        switch destination {
        case .sendToSavings where collectModel.workType == .coins:
            let msn = "msn_saving_coins".localized
            return "\(msn) \(collectModel.task.coinsGranted) KidsCoins"
            
        case .sendToSavings where collectModel.workType == .time:
            let msn = "msn_saving_time".localized
            return "\(msn) \(collectModel.task.timeGranted)"
            
        case .changeByRewards where collectModel.workType == .coins:
            let msn = "msn_change_rewards_by_coins".localized
            return "\(totalAvailableCoins(for: collectModel)) KidsCoins \(msn)"
            
        case .changeByRewards where collectModel.workType == .time:
            let msn = "msn_change_rewards_by_time".localized
            return "\(totalAvailableHours(for: collectModel)) \(getDescriptionType(type: .time)) \(msn)"
            
        case .assignToGoal where collectModel.workType == .coins:
            return "msn_change_goals_by_coins".localizedWithParams(arguments: [collectModel.task.coinsGranted.description])
            
        case .assignToGoal where collectModel.workType == .time:
            return "msn_change_goals_by_time".localizedWithParams(arguments: [collectModel.task.timeGranted])
            
        default:
            return "-"
        }
    }
    
    public var titleCreateNewTask: String {
        "title_create_new_task".localized.capitalizingFirstLetter()
    }
    
    public var msnLoading: String {
        "loading".localized.capitalizingFirstLetter()
    }
    
    public var msnReachGoalCoin: String {
        "msn_reach_goal_coin".localized.capitalizingFirstLetter()
    }
    
    public var msnReachGoalTime: String {
        "msn_reach_goal_time".localized.capitalizingFirstLetter()
    }
    
    public var msnGoalEmpty: String {
        "msn_goal_empty".localized.capitalizingFirstLetter()
    }
    
    public var msnRewardsEmpty: String {
        "msn_rewards_empty".localized.capitalizingFirstLetter()
    }
    
    public var msnChangeRewardEnable: String {
        "msn_change_reward_enable".localized.capitalizingFirstLetter()
    }
    
    public var msnChangeRewardDisabled: String {
        "msn_change_reward_disabled".localized.capitalizingFirstLetter()
    }
    
    public var msnChectAcceptCollect: String {
        "msn_check_accept_collect".localized.capitalizingFirstLetter()
    }
    
    public func msnExchangeReward(value: String, nameReward: String) -> String {
        return "confirm_exchange_reward_message".localizedWithParams(arguments: value, nameReward)
    }
    
    public func msnAssigCollectTaskToGoal(collectModel: FHKRewardPrepareChangeParams) -> String {
        let valueTask = getValueTask(type: collectModel.workType.value, task: collectModel.task)
        let type = getDescriptionType(type: collectModel.workType)
        
        let typeWithValueCalculated = "\(valueTask) \(type)"
        let msnAssignCollectTaskGoal = "msn_assign_collect_task_goal".localizedWithParams(arguments: [typeWithValueCalculated])
        return msnAssignCollectTaskGoal
    }
    
    public func getValueTask(type: String, task: FHKCreateTaskEntity) -> Int {
        type == FHKWorkType.coins.value ? task.coinsGranted : task.timeGranted.asHours
    }
    
    public func getDescriptionType(type: FHKWorkType) -> String {
        type == .coins ? "KidsCoins" : "title_hours".localized.capitalizingFirstLetter()
    }
    
    public func titleButtonColletTask(collectType: FHKRewardDestinationType) -> String {
        switch collectType {
        case .sendToSavings, .assignToGoal:
            return "continue".localized.uppercased()
            
        case .changeByRewards:
            return "title_view_ticket_golden".localized.uppercased()
        }
    }
    
    public func msnColletTaskSuccess(collectType: FHKRewardDestinationType) -> String {
        switch collectType {
        case .sendToSavings:
            return "msn_update_balance_success".localized.capitalizingFirstLetter()
            
        case .changeByRewards:
            return "msn_collect_reward_success".localized.capitalizingFirstLetter()
            
        case .assignToGoal:
            return "msn_collect_goal_success".localized.capitalizingFirstLetter()
        }
    }
    
    public var msnUpdateBalanceFail: String {
        "msn_update_balance_fail".localized.uppercased()
    }
    
    public var errorModalMessage: String {
        !msnUserError.isEmpty ? msnUserError : msnUpdateBalanceFail
    }
    
    public func confirmErrorModalButtonTitle() -> String {
        isSessionExpired ? "continue".localized.uppercased() : titleRetry
    }
    
    public var titleBtnCancel: String {
        "cancel".localized.capitalizingFirstLetter()
    }
    
    public var titleBtnOk: String {
        "title_btn_yes".localized.capitalizingFirstLetter()
    }
    
    public var titleBtnNo: String {
        "title_btn_no".localized.capitalizingFirstLetter()
    }
    
    public var titleSendToSavings: String {
        "title_send_to_savings".localized.uppercased()
    }
    
    public var titleRetry: String {
        "title_retry".localized.uppercased()
    }
    
    public var msnCreateGoalMemberDataUncompleted: String {
        "msn_create_goal_member_data_uncompleted".localized.capitalizingFirstLetter()
    }
    
    public var rewardsCollectTitle: String {
        "collect_reward".localized.uppercased()
    }
    
    public var titleYes: String {
        "title_yes".localized.uppercased()
    }
    
    public var titleNo: String {
        "title_no".localized.uppercased()
    }
    
    public var titleHours: String {
        "title_hours".localized
    }
    
    public var parentEmail: String {
        inject.fhkConfiguration.parentMail() ?? ""
    }
    
    public func imageBanner(type: FHKWorkType) -> Image {
        if type == .coins {
            return .fintechkidsCoins
                .resizable()
        } else {
            return .fintechkidsTime
                .resizable()
        }
    }
    
    public func getMassageGoalCard(measureType: String) -> String {
        if measureType.lowercased() == FHKWorkType.coins.value.lowercased() {
            return msnReachGoalCoin
        } else {
            return msnReachGoalTime
        }
    }
    
    public func getLottieAnimation(measureType: String) -> String {
        if measureType.lowercased() == FHKWorkType.coins.value.lowercased() {
            return Lotties.coin
        } else {
            return Lotties.hours
        }
    }
    
    public func getHeightImageCard(measureType: String) -> CGFloat {
        if measureType.lowercased() == FHKWorkType.coins.value.lowercased() {
            return 200
        } else {
            return 160
        }
    }
    
    public func toastInfo(msn: String, type: ToastType) -> FHKToastInfo {
        FHKToastInfo(type: type, message: msn, hasIcon: true)
    }
    
    public var msnUserError: String = ""
    
    public enum State: Equatable {
        case loading
        case loaded
        case finish(result: FHKActionResult)
    }
    
    public var collectState: State = .loading
    
    public var balance: FHKBalanceEntity?
    public var goalParentList: [FHKGoalParentEntity] = []
    public var goalMemberList: [FHKGoalMemberEntity] = []
    public var rewardCollectList: [FHKRewardParentEntity] = []
    public var goldenTicket: FHKRewardChangeEntity?
    public var activeDestinationOverride: FHKRewardDestinationType?
    public var isSubmitting: Bool = false
    public var isSessionExpired: Bool = false
    
    func getProgress(for goalId: Int) -> FHKGoalMemberEntity? {
        goalMemberList.first(where: { $0.goalId == goalId })
    }
    
    func getCoinsValueUpdated(coinsGranted: Int) -> Int {
        let coinsCurrent = balance?.coinsObtained ?? 0
        return coinsCurrent + coinsGranted
    }
    
    func getTimeValueUpdated(timeGranted: String) -> String {
        let hoursCurrent = (balance?.timeObtained ?? "0").asHours
        let totalHours = hoursCurrent + timeGranted.asHours
        return "\(totalHours) \(titleHours)"
    }
    
    func isGoalCompleted(goalId: Int?) -> Bool {
        guard let id = goalId, let progress = goalMemberList.first(where: { $0.goalId == id }) else {
            return false // If you haven't started it, it's not completed.
        }
        // We compare the accumulated data with the total target.
        return progress.accumulatedValue >= progress.rewardsSystemValue
    }
    
    func isGoalMemberCurrentlyInProgress(goalId: Int) -> (isInProgress: Bool, memberGoal: FHKGoalMemberEntity?, valueCurrentWinned: Int?) {
        guard let goal = goalMemberList.first(where: { $0.goalId == goalId }) else {
            return (false, nil, nil)
        }

        return (true, goal, goal.accumulatedValue)
    }
    
    func goalMemberCurrent(goalParentId: Int) -> FHKGoalMemberEntity? {
        guard let goal = goalMemberList.first(where: { $0.goalId == goalParentId }) else {
            return nil
        }
        
        return goal
    }
    
    func coinsSurplusUpdateBalance(surplus: Int, memberID: UUID) -> FHKUpdateBalanceParams {
        let newValueCoins = getCoinsValueUpdated(coinsGranted: surplus)
        let currentValueTime = (balance?.timeObtained ?? "0 \(titleHours)")
        return FHKUpdateBalanceParams(memberID: memberID,
                                      coinsObtained: newValueCoins,
                                      timeObtained: currentValueTime)
    }
    
    func updateBalanceMember (type: FHKWorkType, params: FHKRewardPrepareChangeParams) -> FHKUpdateBalanceParams {
        var coinsValue = 0
        var timeValue = "0 \(titleHours)"
        
        switch type {
        case .coins:
            coinsValue = getCoinsValueUpdated(coinsGranted: params.task.coinsGranted)
            timeValue = balance?.timeObtained ?? "0 \(titleHours)"
            
        case .time:
            let valueCurrent = balance?.timeObtained.asHours ?? 0
            let valueGranted = params.task.timeGranted.asHours
            let valueTimeFinal = valueCurrent + valueGranted
            timeValue = "\(valueTimeFinal) \(titleHours)"
            coinsValue = balance?.coinsObtained ?? 0
        }
        
        return FHKUpdateBalanceParams(memberID: params.memberId,
                                      coinsObtained: coinsValue,
                                      timeObtained: timeValue)
    }
    
    func timeSurplusUpdateBalance(surplus: Int, memberID: UUID) -> FHKUpdateBalanceParams {
        let newValueTime = getTimeValueUpdated(timeGranted: "\(surplus) \(titleHours)")
        let currentValueCoins = (balance?.coinsObtained ?? 0)
        return FHKUpdateBalanceParams(memberID: memberID,
                                      coinsObtained: currentValueCoins,
                                      timeObtained: newValueTime)
    }
    
    func getParamsUpdateSurplusBalance(type: String, surplus: Int, memberID: UUID) -> FHKUpdateBalanceParams {
        let workType = FHKWorkType(rawValue: type) ?? .coins
        
        switch workType {
        case .coins:
            return coinsSurplusUpdateBalance(surplus: surplus, memberID: memberID)
        case .time:
            return timeSurplusUpdateBalance(surplus: surplus, memberID: memberID)
        }
    }
    
    func calculateGoalUpdate(currentAccumulated: Int,
                             currentEarned: Int,
                             goalTarget: Int
    ) -> (newAccumulated: Int, surplusForBalance: Int
    ) {
        let total = currentAccumulated + currentEarned
        let newAccumulated = min(total, goalTarget)
        let surplusForBalance = max(0, total - goalTarget)
        return (newAccumulated, surplusForBalance)
    }
}
