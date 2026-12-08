//
//  RoutesDestination.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 8/9/26.
//

import SwiftUI
import FHKCore
import FHKDomain
import FHKAuth
import FHKHome
import FHKMembers
import FHKGoals
import FHKTasks
import FHKRewards
import FHKDesignSystem

extension RoutesDestination {
    
    @MainActor
    static func registerResolver() {
        viewResolver = { destination in
            AnyView(resolveView(for: destination))
        }
    }
    
    @MainActor @ViewBuilder
    private static func resolveView(for destination: RoutesDestination) -> some View {
        switch destination {
        case .language:
            FHKLanguageScreen()
            
        case .login:
            FHKLoginScreen()
            
        case .register:
            FHKRegisterScreen()
            
        case .forgotPassword:
            FHKForgotScreen()
            
        case .home:
            FHKHomeScreen()
            
        case .members:
            FHKRegisterMembersScreen()
            
        case .memberDetail(let memberID, let myGoalMember, let rewardPending):
            let goalsMember = myGoalMember.value(as: [FHKGoalMemberEntity].self) ?? []
            let rewards = rewardPending.value(as: [FHKRewardChangeEntity].self) ?? []
            FHKMemberDetailScreen(memberID, myGoals: goalsMember, myRewardPending: rewards)
            
        case .profile:
            FHKProfileScreen()
            
        case .listGoals:
            FHKGoalListScreen()
            
        case .createGoals:
            FHKGoalCreateScreen()
            
        case .listRewards:
            FHKRewardListScreen()
            
        case .createRewards:
            FHKRewardCreateScreen()
            
        case .collectReward(let changeParams, let memberEntity):
            if let prepareChangeParams = changeParams.value(as: FHKRewardPrepareChangeParams.self),
               let member = memberEntity.value(as: FHKMemberEntity.self) {
                
                FHKRewardCollectScreen(changeParams: prepareChangeParams,
                                       memberEntity: member)
            } else {
                FHKRoutingErrorView()
            }
   
        case .presentGoldenTicket(let payload):
            if let ticket = payload.value(as: FHKRewardChangeEntity.self) {
                FHKRewardGoldenTicketScreen(ticketEntity: ticket)
            } else {
                FHKRoutingErrorView()
            }
            
        case .tasks(let memberEntity, let isFromChildSelection):
            let member = memberEntity?.value(as: FHKMemberEntity.self)
            FHKTasksScreen(member: member, isFromChildSelection: isFromChildSelection)
            
            
        case .startTask(let taskEntity, let memberEntity):
            if let task = taskEntity.value(as: FHKCreateTaskEntity.self),
                let member = memberEntity.value(as: FHKMemberEntity.self) {
                FHKTaskStartScreen(task: task, member: member)
            } else {
                FHKRoutingErrorView()
            }
            
        case .createTasks:
            FHKTaskCreateScreen()
            
        case .createMembers:
            EmptyView()
        }
    }
}
