//
//  FHKHomeScreen.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 8/9/26.
//

import SwiftUI
import FHKDesignSystem
import FLibUtils
import FHKCore
import FHKDomain

public struct FHKHomeScreen: View {
    @State private var viewModel: FHKHomeScreenVM
    @Router private var router: NavigationRouter<RoutesDestination>
    @State private var showPermissions = false
    @State private var selectedMenuTabBarIndex = 0
    @State var isOpen: Bool = false
    
    public init() {
        self._viewModel = State(initialValue: FHKHomeScreenVM())
    }
    
    public var body: some View {
        FHKScreenContainer(
            headerContent: {
                VStack(alignment: .leading) {
                    headerView
                    
                    /// section members of family
                    membersView
                }
            },
            content: {
                VStack {
                    ScrollView {
                        /// section rewards list
                        rewardsCollectedView
                        
                        /// section goals list
                        goalMemberFamilyView
                        
                        // validate without data
                        if viewModel.viewState.isContentDataFamilyEmpty {
                            contentDataFamilyEmptyView
                        }
                    }
                    .refreshable {
                        loadAllInformation(isForce: true)
                    }
                    .fullScreenCover(isPresented: $showPermissions) {
                        FHKPermissionView(provider: viewModel.fhkCameraPermission)
                    }
                    
                    Spacer()
                    if !viewModel.viewState.menuTabBarItems.isEmpty {
                        botomBarView
                    }
                }
                .ignoresSafeArea(edges: .bottom)
                .ignoresSafeArea(edges: .top)
                .onAppear {
                    loadAllInformation(isForce: false)
                    if viewModel.fhkCameraPermission.status() != .authorized {
                        showPermissions = true
                    }
                }
            }
        )
        .observeLanguage()
    }
    
    private func loadAllInformation(isForce: Bool) {
        Task {
            async let fetchMembers: () = viewModel.action(.fetchMembers(force: isForce))
            async let fetchRewards: () = viewModel.action(.fetchRewardsCollectedMember(force: isForce))
            async let fetchGoals: () = viewModel.action(.fetchGoalsMember(force: isForce))
            async let fetchItemMenu: () = viewModel.action(.fetchInformationMenu)
            await _ = (fetchMembers, fetchRewards, fetchGoals, fetchItemMenu)
            
            await viewModel.isContentDataFamilyEmpty()
        }
    }
    
    var headerView: some View {
        HStack {
            Text("\(viewModel.viewState.titleNameFamily) (\(viewModel.familyMembersList.count))")
                .font(.PangramSans.bold(FHKSize.size20))
                .foregroundStyle(FHKColor.purpleBackground)
            
            Spacer()
            
            AvatarView(name: viewModel.viewState.parentEmail, size: FHKSize.size48)
                .onTapGesture {
                    router.navigate(to: .profile)
                }
        }
    }
    
    var membersView: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            VStack(alignment: .leading) {

                LazyHStack(spacing: FHKSpace.space16) {
                    switch viewModel.viewState.familyState {
                    case .skeleton:
                        FHKMemberItem.skeletons(count: 3)
                        
                    case .loaded, .disabled:
                        ForEach(viewModel.familyMembersList) { member in
                            getMemberLoaded(member: member)
                                .isHidden(viewModel.familyMembersList.isEmpty)
                        }
                        
                    case .error:
                        FHKMemberItem(state: .error(viewModel.viewState.titleMembersUnavailable))
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
    
    var rewardsCollectedView: some View {
        VStack(alignment: .leading) {
            Text("\(viewModel.viewState.titleRewardsCollected) (\(viewModel.rewardsCollectedMemberList.count))")
                .font(.PangramSans.slimSemiboldItalic(FHKSize.size20))
                .padding(.leading, FHKSpace.space08)
                //.padding(.top, FHKSpace.space16)
                .colorDegradeStyle(startColor: FHKColor.wine,
                                   endColor: FHKColor.indigo.opacity(0.8))
                .isHidden(viewModel.rewardsCollectedMemberList.isEmpty)
            
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: FHKSpace.space16) {
                    switch viewModel.viewState.rewardsState {
                        
                    case .skeleton:
                        FHKRewardCollectCard.skeletons(count: 3, style: .glass)
                        
                    case .loaded, .disabled:
                        ForEach(viewModel.rewardsCollectedMemberList, id: \.memberReward.id) { ticket in
                            getRewardCollectCardLoaded(reward: ticket)
                                .isHidden(viewModel.rewardsCollectedMemberList.isEmpty)
                        }
                        
                    case .error:
                        FHKRewardCollectCard(state: .error(viewModel.viewState.titleRewardsUnavailable),
                                             style: .glass)
                    }
                }
            }
            .padding(.horizontal, FHKSpace.space08)
        }
        .padding(.top, FHKSpace.space96)
    }
    
    var goalMemberFamilyView: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("\(viewModel.viewState.msnGoalsInCurse) (\(viewModel.goalMemberList.count))")
                .font(.PangramSans.slimSemiboldItalic(FHKSize.size20))
                .padding(.leading, FHKSpace.space08)
                .padding(.top, FHKSpace.space32)
                .colorDegradeStyle(startColor: FHKColor.wine,
                                   endColor: FHKColor.indigo.opacity(0.8))
                .isHidden(viewModel.goalMemberList.isEmpty)

            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: FHKSpace.space16) {
                    switch viewModel.viewState.goalsState {
                        
                    case .skeleton:
                        GoalCardView.skeletons(count: 3)
                        
                    case .loaded, .disabled:
                        ForEach(viewModel.goalMemberList) { goal in
                            GoalCardView(id: goal.goalId,
                                            state: viewModel.viewState.goalsState,
                                            current: Double(goal.accumulatedValue),
                                            total: Double(goal.rewardsSystemValue),
                                            title: goal.name.uppercased(),
                                            workType: goal.rewardsSystemType,
                                            action: { _ in
                            })
                            .isHidden(viewModel.goalMemberList.isEmpty)
                        }
                        
                    case .error:
                        GoalCardView.error(msn: viewModel.viewState.titleGoalUnavailable)
                    }
                }
            }
            .frame(height: FHKSize.size180)
            .padding(.horizontal, FHKSpace.space08)
        }
    }
    
    var contentDataFamilyEmptyView: some View {
        VStack(spacing: FHKSpace.space24) {
            Spacer()
            VStack(spacing: FHKSpace.space16) {
                Image(systemName: "figure.2.and.child.holdinghands")
                    .font(.system(size: 40, weight: .medium))
                    .foregroundStyle(Color.gray.opacity(0.55))
                    .padding(.bottom, FHKSpace.space16)
                
                VStack(spacing: FHKSpace.space08) {
                    Text(viewModel.viewState.msnHomeEmptyCreateHint)
                        .font(.subheadline) // o .font(.PangramSans.regular(15))
                        .foregroundStyle(Color.secondary)
                        .multilineTextAlignment(.center)
                        .lineSpacing(FHKSpace.space04)
                }
            }
            .padding(.horizontal, FHKSpace.space24)
            .padding(.vertical, FHKSpace.space28)
            
            VStack(spacing: FHKSpace.space08) {
                Image(systemName: "chevron.down")
                    .font(.PangramSans.bold(FHKSize.size14))
                    .foregroundStyle(Color.gray.opacity(0.4))
                Image(systemName: "chevron.down")
                    .font(.PangramSans.bold(FHKSize.size14))
                    .foregroundStyle(Color.gray.opacity(0.25))
            }
            Spacer()
        }
        .padding(.bottom, FHKSpace.space24)
    }
    
    var botomBarView: some View {
        FHKBottomBarContainer(
            items: viewModel.viewState.menuTabBarItems,
            selectedIndex: $selectedMenuTabBarIndex
        ) { item in
            print("Click en \(item.title)")
        } floatingButton: {
            floatMenuView
        }
    }
    
    var floatMenuView: some View {
        HStack {
           Spacer()
            
            FloatMenu(options: viewModel.viewState.options, isOpen: $isOpen,
                      callback: { menu in
                switch menu {
                case .members:
                    router.navigate(to: .members)
                    
                case .tasks:
                    router.navigate(to: .tasks(member: nil, isFromChildSelection: false))
                    
                case .goals:
                    router.navigate(to: .listGoals)
                    
                case .rewards:
                    router.navigate(to: .listRewards)
                }
                print(index)
            })
            .accessibilityIdentifier("btn_float_menu_id")
            
            Spacer()
        }
    }
}

private extension FHKHomeScreen {
    
    func getMemberLoaded(member: FHKMemberEntity) -> FHKMemberItem {
        FHKMemberItem(id: viewModel.getId(member: member),
                      avatarName: viewModel.getAvatarMember(member: member),
                      nameMember: viewModel.getNameMember(member: member),
                      state: viewModel.viewState.getStateItemMemberComponent(
                        memberName: viewModel.getNameMember(member: member),
                        avatarName: viewModel.getAvatarMember(member: member)
                      ),
                      action: { _ in
            let myGoals = viewModel.getListGoalForMember(memberId: member.identificationUUID)
            router.navigate(to: .memberDetail(member.identificationUUID,
                                              myGoals: myGoals.asPayload,
                                              rewards: viewModel.getListRewardForMember(memberId: member.identificationUUID).asPayload))
        })
        
    }
    
    func getRewardCollectCardLoaded(reward: FHKRewardChangeEntity) -> FHKRewardCollectCard {
        FHKRewardCollectCard(state: .loaded,
                             style: .glass,
                             id: reward.memberReward.id,
                             memberName: reward.memberReward.member.memberName,
                             avatarName: reward.memberReward.member.avatarName,
                             taskName: reward.memberReward.nameTask ?? "-",
                             rewardName: reward.memberReward.nameReward,
                             titleBtnPay: viewModel.viewState.titleBtnPay)
    }
}

// Para ver unicamente la pantalla
#Preview("Design / Isolated UI") {
    FHKPreview {
        FHKHomeScreen()
            .withPreviewRouter()
    }
}

// Para probar el flujo de navegación y la interacción real
#Preview("Navigation / Full Flow") {
    FHKPreview {
        AppNavigationContainer {
            FHKHomeScreen()
        }
    }
}

