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

@MainActor
public struct FHKRewardCollectViewState {
    
    public func getTitleTypeReceive(collectModel: FHKRewardPrepareChangeParams) -> String {
        
        switch collectModel.destinationType {
//        case .sendToSavings where collectModel.workType == .coins:
//            let msn = "msn_saving_coins".localized
//            return "\(msn) \(collectModel.task.coinsGranted) KidsCoins"
//            
//        case .sendToSavings where collectModel.workType == .time:
//            let msn = "msn_saving_time".localized
//            return "\(msn) \(collectModel.task.timeGranted)"
//            
//        case .changeByRewards where collectModel.workType == .coins:
//            let msn = "msn_change_rewards_by_coins".localized
//            return "\(collectModel.task.coinsGranted) KidsCoins \(msn)"
//            
//        case .changeByRewards where collectModel.workType == .time:
//            let msn = "msn_change_rewards_by_time".localized
//            return "\(collectModel.task.timeGranted) \(msn)"
//            
//        case .assignToGoal where collectModel.workType == .coins:
//            let msnCoins = "msn_change_goals_by_coins".localized
//            return "\(msnCoins)\(collectModel.task.coinsGranted) KidsCoins".capitalizingFirstLetter()
//            
//        case .assignToGoal where collectModel.workType == .time:
//            let msnTime = "msn_change_goals_by_time".localized
//            return "\(msnTime) \(collectModel.task.timeGranted)".capitalizingFirstLetter()
            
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
    
    public func msnAssigCollectTaskToGoal(collectModel: FHKRewardPrepareChangeParams) -> String {
//        let valueTask = getValueTask(type: collectModel.workType, task: collectModel.task)
//        let type = getDescriptionType(type: collectModel.workType)
//        
//        let typeWithValueCalculated = "\(valueTask) \(type)"
//        let msnAssignCollectTaskGoal = "msn_assign_collect_task_goal".localizedWithArg(arguments: typeWithValueCalculated)
        return "msnAssignCollectTaskGoal"
    }
    
    public func getValueTask(type: FHKWorkType, task: FHKCreateTaskEntity) -> Int {
        type == .coins ? task.coinsGranted : task.timeGranted.asHours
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
    
    public var titleBtnCancel: String {
        "cancel".localized.capitalizingFirstLetter()
    }
    
    public var titleBtnOk: String {
        "title_btn_yes".localized.capitalizingFirstLetter()
    }
    
    public var msnCreateGoalMemberDataUncompleted: String {
        "msn_create_goal_member_data_uncompleted".localized.capitalizingFirstLetter()
    }
    
    public var rewardsCollectTitle: String {
        "collect_reward".localized.uppercased()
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
    public var goldenTicket: FHKGoalMemberEntity?
    
    func getProgress(for goalId: Int) -> FHKGoalMemberEntity? {
        goalMemberList.first(where: { $0.goalId == goalId })
    }
    
    func isGoalCompleted(goalId: Int?) -> Bool {
        guard let id = goalId, let progress = goalMemberList.first(where: { $0.goalId == id }) else {
            return false // If you haven't started it, it's not completed.
        }
        // We compare the accumulated data with the total target.
        return progress.accumulatedValue >= progress.rewardsSystemValue
    }
}
