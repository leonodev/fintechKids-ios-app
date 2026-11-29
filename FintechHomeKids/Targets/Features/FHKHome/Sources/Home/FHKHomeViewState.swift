//
//  FHKHomeViewState.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 6/9/26.
//

import SwiftUI
import Observation
import FHKDesignSystem
import FHKDomain
import FHKCore
import FLibUtils

@Observable
@MainActor
public class FHKHomeViewState {
    var options: [FloatMenu.Option]
    var menuTabBarItems: [FHKMenuTabBar.Item] = []
    var isContentDataFamilyEmpty: Bool = false

    public var errorNameMember: String {
        "error_name_member".localized.capitalizingFirstLetter()
    }
    
    public var errorFetchMembers: String {
        "msn_fetch_members_error".localized.capitalizingFirstLetter()
    }
    
    public var errorRewardCollect: String {
        "msn_fetch_rewards_collect_error".localized.capitalizingFirstLetter()
    }
    
    public var msnErrorFetchGoalList: String {
        "msn_error_fetch_goal_list".localized.capitalizingFirstLetter()
    }
    
    public var titleMemberFamily: String {
        "title_members_family".localized.uppercased()
    }
    
    public var titleRewardsCollected: String {
        "title_rewards_collected".localized.uppercased()
    }
 
    public var titleBtnPay: String {
        "title_pay".localized.uppercased()
    }
    
    public var titleRewardsUnavailable: String {
        "rewards_unavailable".localized.capitalizingFirstLetter()
    }
    
    public var titleGoalUnavailable: String {
        "goals_unavailable".localized.capitalizingFirstLetter()
    }
    
    public var titleMembersUnavailable: String {
        "members_unavailable".localized.capitalizingFirstLetter()
    }
    
    public var msnGoalsInCurse: String {
        "msn_goals_in_curse".localized.uppercased()
    }
    
    public var titleNameFamily: String {
        let title = "title_family".localized.capitalizingFirstLetter()
        return "\(title): \(String(nameFamily).capitalizingFirstLetter())"
    }
    
    public var msnHomeEmptyCreateHint: String {
        "home_empty_create_hint".localized.capitalizingFirstLetter()
    }
    
    public var parentEmail: String {
        inject.fhkConfiguration.parentMail() ?? ""
    }
    
    public var nameFamily: String {
        inject.fhkConfiguration.familyName() ?? ""
    }
    
    public var stateItemMemberComponent: ComponentState = .skeleton
    
    // Independent states by component
    public var familyState: FHKComponentStateType = .skeleton
    public var rewardsState: FHKComponentStateType = .skeleton
    public var goalsState: FHKComponentStateType = .skeleton

    init() {
        options = [
            .init(title: "title_menu_member".localized.capitalizingFirstLetter(),
                  image: .init(systemName: "person.crop.circle.badge.plus"),
                  color: FHKColor.wine,
                  menuType: .members,
                  identifier: "btn_menu_member_id"),
            
                .init(title: "title_menu_tasks".localized.capitalizingFirstLetter(),
                      image: .init(systemName: "house"),
                      color: FHKColor.wine.opacity(0.8),
                      menuType: .tasks,
                      identifier: "btn_menu_tasks_id"),
            
                .init(title: "title_menu_goal".localized.capitalizingFirstLetter(),
                      image: .init(systemName: "note.text.badge.plus"),
                      color: FHKColor.ultraPurple.opacity(0.8),
                      menuType: .goals,
                      identifier: "btn_menu_goals_id"),
            
                .init(title: "title_menu_rewards".localized.capitalizingFirstLetter(),
                      image: .init(systemName: "gamecontroller"),
                      color: FHKColor.ultraPurple,
                      menuType: .rewards,
                      identifier: "btn_menu_rewards_id")
        ]
    }
    
    public func settingMenuOption(items: [FHKMenuHomeItem]) {
        for item in items {
            menuTabBarItems.append(
                FHKMenuTabBar.Item(title: item.label_localized_key.localized.capitalizingFirstLetter(),
                                   activeIcon: getIconMenuHome(option: item.name),
                                   lockedIcon: getIconMenuHome(option: item.name, isEnable: false),
                                   isDisabled: !item.active)
            )
        }
    }
    
    public func getStateItemMemberComponent(memberName: String, avatarName: String) -> FHKComponentStateType {
        let isInfoComplete = !memberName.isEmpty && !avatarName.isEmpty
        return isInfoComplete ? .loaded : .error(errorNameMember)
    }
}

private extension FHKHomeViewState {
    func getIconMenuHome(option: String, isEnable: Bool = true) -> Image {
        switch option {
        case "payments":
            isEnable ? .paidEnable : .paidDisable
            
        case "transfers":
            isEnable ?  .transferMemberEnable : .transferMemberDisable
            
        case "loans":
            isEnable ?  .loansMemberEnable : .loansMemberDisable
            
        case "savings":
            isEnable ?  .savingsEnable : .savingsDisabled
            
        default:
            Image("")
        }
    }
}
