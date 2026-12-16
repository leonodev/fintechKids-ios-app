//
//  FHKRewardCollectScreen.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 26/9/26.
//

import SwiftUI
import FHKCore
import FHKDesignSystem
import FHKDomain

public struct FHKRewardCollectScreen: View {
    @State private var viewModel: FHKRewardCollectScreenVM
    @Router private var router: NavigationRouter<RoutesDestination>
    
    @State private var isAcceptConditions: Bool = false
    @State private var selectedGoalID: Int = 0
    
    let changeParams: FHKRewardPrepareChangeParams
    let memberEntity: FHKMemberEntity
    
    public init(changeParams: FHKRewardPrepareChangeParams, memberEntity: FHKMemberEntity) {
        self.changeParams = changeParams
        self.memberEntity = memberEntity
        self._viewModel = State(initialValue: FHKRewardCollectScreenVM())
    }
    
    public var body: some View {
        FHKScreenContainer(
            headerContent: {
                Text(viewModel.viewState.rewardsCollectTitle)
            },
            content: {
                switch viewModel.viewState.collectState {
                    
                case .loading:
                    loadingView
                    
                case .finish, .loaded:
                    loadedView
                }
            }
        )
        .observeLanguage()
        .onChange(of: viewModel.viewState.collectState) { _, state in
            switch state {
            case .finish(let result):
                let isSuccess = (result == .success)
                viewModel.fhkModal.show(onDismiss: {},
                                        content: {
                    modalInformationView(isSuccess: isSuccess)
                })
            default:
                break
            }
        }
        .onAppear {
            Task {
                async let fetchMyBalance: () = viewModel.action(.fetchBalance(memberId: memberEntity.identificationUUID))
                async let fetchParentGoals: () = viewModel.action(.fetchParentGoals(force: false))
                async let fetchMyMemberGoals: () = viewModel.action(.fetchMemberUniqueGoals(memberId: memberEntity.identificationUUID,
                                                                                            force: false))
                async let fetchParentRewards: () = viewModel.action(.fetchRewards(force: false))
                await _ = (fetchMyBalance, fetchParentGoals, fetchMyMemberGoals, fetchParentRewards)
            }
        }
    }
    
    var loadingView: some View {
        LoadingView(msn: viewModel.viewState.msnLoading)
    }
    
    var loadedView: some View {
        VStack {
            switch (changeParams.destinationType, changeParams.workType) {
                
            case (.sendToSavings, .time):
                FHKTimeBadge(amount: "\(viewModel.viewState.balance?.timeObtained ?? "0")")
                msnInformativeView // Helper para el mensaje
                bannerPathView // Banner
                checkConditionView
                
                Spacer()
                continueButtonView
                
            case (.sendToSavings, .coins):
                FHKCoinBadge(amount: "\(viewModel.viewState.balance?.coinsObtained ?? 0)")
                msnInformativeView
                bannerPathView // Banner
                checkConditionView
                
                Spacer()
                continueButtonView

            case (.changeByRewards, .time):
                checkEmpty(viewModel.viewState.rewardCollectList, msn: viewModel.viewState.msnRewardsEmpty) {
                    makeRewardsTimeView()
                }

            case (.changeByRewards, .coins):
                checkEmpty(viewModel.viewState.rewardCollectList, msn: viewModel.viewState.msnRewardsEmpty) {
                    makeRewardsCoinView()
                }

            case (.assignToGoal, _):
                checkEmpty(viewModel.viewState.goalParentList, msn: viewModel.viewState.msnGoalEmpty) {
                    makeGoalsView()
                        .task { await viewModel.action(.filterGoals(params: changeParams)) }
                }
            }
        }
    }
    
    private var continueButtonView: some View {
        FHKButtonPrimary(title: viewModel.viewState.titleButtonColletTask(
            collectType: changeParams.destinationType),
                         textColor: FHKColor.lunarSand,
                         style: .outlined,
                         state: isAcceptConditions ? .enabled : .disabled,
                         mode: .solid,
                         action: {
            Task {
                let params = viewModel.viewState.updateBalanceMember(type: changeParams.workType, params: changeParams)
                await viewModel.action(.updateBalance(params: params))
            }
        })
        .padding()
    }
    
    @ViewBuilder
    private func checkEmpty<T>(_ list: [T], msn: String, @ViewBuilder content: () -> some View) -> some View {
        if list.isEmpty {
            makeEmptyView(msn: msn)
        } else {
            VStack(alignment: .leading) {
                msnInformativeView
                    .padding(.leading, FHKSpace.space16)
                content()
            }
        }
    }
    
    // MARK: Goals Views
    @ViewBuilder
    private func makeGoalsView() -> some View {
        ZStack(alignment: .bottomTrailing) {
            ScrollView {
                LazyVStack(alignment: .center, spacing: 0) {
                    ForEach(viewModel.viewState.goalParentList) { goal in
                        CardView(data: goal,
                                 isSelected: selectedGoalID == goal.id,
                                    action: { _ in
                            if !viewModel.viewState.isGoalCompleted(goalId: goal.id) {
                                self.selectedGoalID = goal.id
                                viewModel.fhkModal.show(onDismiss: {},
                                                        content: {
                                    FHKConfirmationView(message: viewModel.viewState.msnAssigCollectTaskToGoal(
                                        collectModel: changeParams),
                                                        confirmButtonText: viewModel.viewState.titleBtnOk,
                                                        cancelButtonText: viewModel.viewState.titleBtnCancel,
                                                        confirmAction: {
                                        Task {
                                            viewModel.fhkModal.dismiss()
                                            
                                            let valueTask = viewModel.viewState.getValueTask(type: goal.measureType, task: changeParams.task)
                                            let result = viewModel.viewState.isGoalMemberCurrentlyInProgress(goalId: goal.id)
                                            let goalCurrentMember = viewModel.viewState.goalMemberCurrent(goalParentId: goal.id)
                                            
                                            let (newAccumulated, surplus) = viewModel.viewState.calculateGoalUpdate(
                                                currentAccumulated: goalCurrentMember?.accumulatedValue ?? 0,
                                                currentEarned: valueTask,
                                                goalTarget: goal.value
                                            )
                                             
                                            // If is by update member's goal
                                            if result.isInProgress, let id = result.memberGoal?.id {

                                                let updateGoalMemberParams = FHKUpdateGoalMemberParams(accumulatedValue: newAccumulated,
                                                                                                       rewardsSystemType: goal.measureType,
                                                                                                       rewardsSystemValue: goal.value,
                                                                                                       name: goal.name
                                                                                           )
                                                await viewModel.action(.updateMemberGoal(goalId: id,
                                                                                         params: updateGoalMemberParams))
                                            }
                                            // If is by crete member's goal
                                            else {
                                                let createGoalMemberParams = FHKGoalMemberParams(goalId: goal.id,
                                                                                           memberId: memberEntity.identificationUUID,
                                                                                           rewardsSystemType: goal.measureType,
                                                                                           rewardsSystemValue: goal.value,
                                                                                           accumulatedValue: newAccumulated,
                                                                                           parentEmail: viewModel.viewState.parentEmail,
                                                                                           name: goal.name
                                                )
                                                await viewModel.action(.createMemberGoal(params: createGoalMemberParams))
                                            }
                                            
                                            
                                            if surplus > 0 {
                                                let paramsExcess = viewModel.viewState.getParamsUpdateSurplusBalance(type: goal.measureType,
                                                                                                              surplus: surplus,
                                                                                                              memberID: memberEntity.identificationUUID)
                                                
                                                await viewModel.action(.updateBalance(params: paramsExcess))
                                            }
                                        }
                                    },
                                                        cancelAction: {
                                        viewModel.fhkModal.dismiss()
                                    })
                                })
                            }
                        },
                                    content: {
                            goalContentCardView(goalParent: goal,
                                                isContentDisabled: viewModel.viewState.isGoalCompleted(goalId: goal.id))
                        })
                        .padding()
                    }
                }
            }
            .refreshable {
                await viewModel.action(.fetchParentGoals(force: true))
            }
        }
    }
    
    @ViewBuilder
    private func goalContentCardView(goalParent: FHKGoalParentEntity, isContentDisabled: Bool) -> some View {
        VStack(alignment: .leading) {
            DescriptionCardView(title: goalParent.name.uppercased(),
                                description: "",
                                isEnable: !isContentDisabled)
            
            ZStack(alignment: .topTrailing) {
                HStack(spacing: 0) {
                    Spacer()
                    LottieView(animationName: viewModel.viewState.getLottieAnimation(measureType: goalParent.measureType),
                               loopMode: .playOnce,
                               contentMode: .topLeft)
                    .frame(width: 200,
                           height: viewModel.viewState.getHeightImageCard(measureType: goalParent.measureType))
                }
                .padding(.top, -100)
                .padding(.trailing, -100)
            }
            
            VStack(alignment: .leading) {
                Text("\(goalParent.value)")
                    .font(.PangramSans.bold(FHKSize.size24))
                    .foregroundColor(isContentDisabled
                                     ? FHKColor.gray.opacity(0.5)
                                     : FHKColor.warning)
                
                if let progress = viewModel.viewState.getProgress(for: goalParent.id) {
                    FHKProgressBarView(
                        current: Double(progress.accumulatedValue),
                        total: Double(progress.rewardsSystemValue),
                        workType: goalParent.measureType,
                        color: FHKColor.indigo.opacity(0.7),
                        isDisabled: isContentDisabled
                    )
                    .padding(.vertical, 8)
                }
                
                Text(changeParams.workType == .time
                     ? "\(goalParent.measureType.capitalized)"
                     : "Kids\(goalParent.measureType.capitalized)"
                )
                .font(.PangramSans.bold(FHKSize.size24))
                .foregroundColor(isContentDisabled
                                 ? FHKColor.gray.opacity(0.5)
                                 : FHKColor.indigo.opacity(0.7))
                
                Text(viewModel.viewState.getMassageGoalCard(measureType: goalParent.measureType))
                    .font(.PangramSans.bold(FHKSize.size16))
                    .foregroundColor(isContentDisabled
                                     ? FHKColor.gray.opacity(0.5)
                                     : FHKColor.indigo.opacity(0.6))
                    .padding(.top, 8)
            }
            .padding(.top, -50)
        }
    }
    
    @ViewBuilder
    private func makeEmptyView(msn: String) -> some View {
        ZStack(alignment: .bottomTrailing) {
            ScrollView {
                VStack(alignment: .center, spacing: 0) {
                    
                    LottieView(animationName: Lotties.emptySearch, loopMode: .playOnce)
                        .frame(width: 300, height: 300)
                    
                    Text(msn)
                        .multilineTextAlignment(.center)
                        .font(.PangramSans.bold(FHKSize.size20))
                        .foregroundColor(FHKColor.indigo)
                        .padding(.horizontal)
                }
            }
            .refreshable {
                switch changeParams.destinationType {
                case .sendToSavings:
                    break
                    
                case .changeByRewards:
                    await viewModel.action(.fetchRewards(force: true))
                    
                case .assignToGoal:
                    await viewModel.action(.fetchParentGoals(force: true))
                }
            }
        }
    }
    
    // MARK: Rewards Views
    @ViewBuilder
    private func makeRewardsTimeView() -> some View {
        ZStack(alignment: .bottomTrailing) {
            ScrollView {
                LazyVStack(alignment: .center, spacing: 0) {
                    ForEach(viewModel.viewState.rewardCollectList) { reward in
                        let taskHours = changeParams.task.timeGranted.asHours
                        let isValid = taskHours >= reward.requiredHours
                       
                        if isValid {
                            CardView(data: reward,
                                        isSelected: true,
                                        action: { item in
                                            print(item?.name ?? "-")
                                        },
                                        content: {
                                VStack(alignment: .leading) {
                                    DescriptionCardView(title: reward.name.uppercased(),
                                                        description: "")
                                    
                                    
                                   makeRewardItemView(reward: reward, type: .time)
                                }
                            })
                            .padding()
                        }
                    }
                }
                .padding(.top)
            }
            .refreshable {
                await viewModel.action(.fetchRewards(force: true))
            }
        }
    }
    
    @ViewBuilder
    private func makeRewardsCoinView() -> some View {
        ZStack(alignment: .bottomTrailing) {
            ScrollView {
                LazyVStack(alignment: .center, spacing: 0) {
                    ForEach(viewModel.viewState.rewardCollectList) { reward in
                        
                        let taskCoins = changeParams.task.coinsGranted
                        let isValid = taskCoins >= reward.coinsRequiered
                        
                        if isValid {
                            CardView { _ in } content: {
                                VStack(alignment: .leading) {
                                    DescriptionCardView(title: reward.name.uppercased(),
                                                        description: "")
                                    
                                    
                                    makeRewardItemView(reward: reward, type: .coins)
                                }
                            }
                            .padding()
                        }
                    }
                }
                .padding(.top)
            }
            .refreshable {
                await viewModel.action(.fetchRewards(force: true))
            }
        }
    }
    
    @ViewBuilder
    private func makeRewardItemView(
        reward: FHKRewardParentEntity,
        type: FHKWorkType
    ) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: FHKSpace.space08) {
                
                Text(type == .time ? "\(reward.timeRequiered)" : "\(reward.coinsRequiered) KidsCoins" )
                    .font(.PangramSans.bold(FHKSize.size24))
                    .foregroundColor(FHKColor.warning)
              
                Text(viewModel.viewState.msnChangeRewardEnable)
                .multilineTextAlignment(.leading)
                .font(.PangramSans.bold(FHKSize.size16))
                .foregroundColor(FHKColor.success)
            }
            .padding(.top, FHKSpace.space08)
            
            Spacer()
            
            LottieView(animationName: Lotties.party,
                       loopMode: .loop)
            .frame(width: 100, height: 100)
        }
        .contentShape(Rectangle())
        .onTapGesture {
            let changeValue = type == .time
            ? reward.timeRequiered
            : "\(reward.coinsRequiered) KidsCoins"
            
            viewModel.fhkModal.show(onDismiss: {},
                                    content: {
                
                FHKConfirmationView(
                    message: viewModel.viewState.msnExchangeReward(value: changeValue,
                                                                   nameReward: reward.name.uppercased()),
                    confirmButtonText: viewModel.viewState.titleYes,
                    cancelButtonText: viewModel.viewState.titleNo,
                    confirmAction: {
                    
                    Task {
                        let infoParams = FHKRewardChangeParams(
                            memberId: memberEntity.identificationUUID,
                            parentEmail: viewModel.viewState.parentEmail,
                            taskId: changeParams.task.id,
                            rewardId: reward.id,
                            nameReward: reward.name,
                            claimedValue: changeParams.task.timeGranted
                        )
                        
                        viewModel.fhkModal.dismiss()
                        await viewModel.action(.exchangeByReward(params: infoParams))
                    }
                },
                                    cancelAction: {
                    viewModel.fhkModal.dismiss()
                })
            })
        }
    }
    
    @ViewBuilder
    private func modalInformationView(isSuccess: Bool) -> some View {
        VStack(alignment: .leading, spacing: FHKSpace.space08) {
            FHKInformationView(message: isSuccess
                               ? viewModel.viewState.msnColletTaskSuccess(collectType: changeParams.destinationType)
                               : viewModel.viewState.msnUpdateBalanceFail,
                               type: isSuccess ? .success : .error,
                               confirmButtonText: viewModel.viewState.titleButtonColletTask(collectType: changeParams.destinationType),
                                confirmAction: {
                viewModel.fhkModal.dismiss()
                router.popTo(.home)
                
                if case .changeByRewards = changeParams.destinationType,
                   let info = viewModel.viewState.goldenTicket {
                    router.navigate(to: .presentGoldenTicket(payload: info.asPayload), style: .fullScreenCover)
                }
            })
        }
    }
    
    private var bannerPathView: some View {
        VStack {
            CardView { _ in } content: {
                viewModel.viewState.imageBanner(type: changeParams.workType)
                    .scaledToFit()
            }
            .padding()
        }
    }
    
    private var checkConditionView: some View {
        VStack {
            FHKCheckBox(label: viewModel.viewState.msnChectAcceptCollect,
                        isChecked: $isAcceptConditions)
            .padding(.leading, FHKSpace.space16)
        }
    }
    
    private var msnInformativeView: some View {
        msnInformative(msn: viewModel.viewState.getTitleTypeReceive(collectModel: changeParams))
    }
    
    @ViewBuilder
    private func msnInformative(msn: String) -> some View {
        Text(msn)
            .font(.PangramSans.bold(FHKSize.size16))
            .foregroundColor(FHKColor.indigo.opacity(0.9))
            .padding(.top, FHKSize.size16)
    }
}

// Para ver unicamente la pantalla
#Preview("Design / Isolated UI") {
    FHKPreview {
        FHKRewardCollectScreen(changeParams: FHKRewardPrepareChangeParams(
            memberId: UUID(),
            parentEmail: "parent@domain.com",
            task: FHKCreateTaskEntity.previewItem,
            workType: .coins,
            destinationType: .assignToGoal
        ),
                               memberEntity: FHKMemberEntity.previewItem)
        .withPreviewRouter()
    }
}
