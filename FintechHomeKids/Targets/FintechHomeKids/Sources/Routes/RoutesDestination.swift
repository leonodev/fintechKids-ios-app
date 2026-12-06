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
            let rewards = rewardPending.value(as: [FHKRewardCollectedEntity].self) ?? []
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
            
        case .collectReward(let collectEntity, let memberEntity):
            if let collect = collectEntity.value(as: FHKRewardReceivedEntity.self),
               let member = memberEntity.value(as: FHKRegistersMemberEntity.self) {
                
                FHKRewardCollectScreen(collectEntity: collect,
                                       memberEntity: member)
            } else {
                FHKRoutingErrorView()
            }
   
        case .presentGoldenTicket(let payload):
            if let ticket = payload.value(as: FHKGoldenTicketEntity.self) {
                FHKRewardGoldenTicketScreen(ticketEntity: ticket)
            } else {
                FHKRoutingErrorView()
            }
            
        case .tasks(let memberEntity, let isFromChildSelection):
            let member = memberEntity?.value(as: FHKRegistersMemberEntity.self)
            FHKTasksScreen(member: member, isFromChildSelection: isFromChildSelection)
            
            
        case .startTask(let taskEntity, let memberEntity):
            if let task = taskEntity.value(as: FHKCreateTaskEntity.self),
                let member = memberEntity.value(as: FHKRegistersMemberEntity.self) {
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
