//
//  FHKTaskStartScreen.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 27/9/26.
//

import SwiftUI
import FHKCore
import FHKDesignSystem
import FHKDomain

public struct FHKTaskStartScreen: View {
    @State private var viewModel: FHKTaskStartScreenVM
    @Router private var router: NavigationRouter<RoutesDestination>
    
    var task: FHKCreateTaskEntity
    var member: FHKMemberEntity
    
    public init(task: FHKCreateTaskEntity, member: FHKMemberEntity) {
        self.task = task
        self.member = member
        self._viewModel = State(initialValue: FHKTaskStartScreenVM())
    }
    
    public var body: some View {
        FHKScreenContainer(
            headerContent: {
                Text(viewModel.viewState.titleStart)
                    .font(.PangramSans.bold(FHKSize.size16))
                    .foregroundStyle(FHKColor.indigo)
                    .padding(.top)
            },
            content: {
                switch viewModel.viewState.startTaskState {
                case .loaded, .confirmation, .validation:
                    loadedView
                    
                case .loading:
                    loadingView
                }
            }
        )
        .observeLanguage()
        .onChange(of: viewModel.viewState.startTaskState) { _, state in
            switch state {
            case .validation:
                viewModel.fhkModal.show(
                    onDismiss: {
                        viewModel.viewState.startTaskState = .loaded
                    }, content: {
                        FHKValidatePinModalView(viewModel: viewModel)
                    }
                )
                
            case .confirmation:
                viewModel.fhkModal.show(
                    onDismiss: {
                        viewModel.viewState.startTaskState = .loaded
                    }, content: {
                        proccessRewardModal
                    }
                )
            default:
                break
            }
        }
    }
    
    var loadedView: some View {
        VStack {
            
            VStack(alignment: .leading) {
                descriptionView
                Spacer()
                
                buttonTimerView
                Spacer()
                
                buttonsControlView
                .padding()
            }
            .padding(.horizontal, 24)
            
        }
        
    }
    
    var loadingView: some View {
        LoadingView(msn: viewModel.viewState.msnLoading)
    }
    
    var descriptionView: some View {
        VStack(alignment: .leading) {
            Text("\(viewModel.viewState.titleDescription):")
                .font(.PangramSans.bold(FHKSize.size24))
                .foregroundColor(FHKColor.indigo)
            
            Text("\(task.name)")
                .multilineTextAlignment(.leading)
                .font(.PangramSans.bold(FHKSize.size20))
                .foregroundColor(FHKColor.indigo.opacity(0.7))
            
            Text("\(viewModel.viewState.titleStart):")
                .font(.PangramSans.bold(FHKSize.size24))
                .foregroundColor(FHKColor.indigo)
                .padding(.top)
            
            HStack(spacing: FHKSize.size08) {
                FHKRewardTypeView(value: "\(task.timeGranted)",
                                  type: .time)
                Text("/")
                    .font(.PangramSans.bold(FHKSize.size24))
                    .foregroundColor(FHKColor.indigo)
                
                FHKRewardTypeView(value: "\(task.coinsGranted)",
                                  type: .coins)
            }
        }
        .padding(.top)
    }
    
    var buttonTimerView: some View {
        HStack {
            Spacer()
            
            FHKWatchButton(startTitle: viewModel.viewState.titleStart,
                           stopTitle: viewModel.viewState.titleStop,
                           resetTitle: viewModel.viewState.titleReset,
                           onStop: { dedicatedTime in
                viewModel.viewState.dedicatedTimeTask = dedicatedTime
            })
            
            Spacer()
        }
    }
    
    var buttonsControlView: some View {
        HStack {
            FHKButtonPrimary(title: viewModel.viewState.titleCancel,
                             textColor: FHKColor.indigo,
                             state: .enabled,
                             mode: .glass(.clearWithInteractive),
                             action: {
                router.pop()
            })
            
            FHKButtonPrimary(title: viewModel.viewState.titleApproved,
                             state: viewModel.viewState.buttonAprovalState,
                             mode: .solid,
                             action: {
                viewModel.viewState.startTaskState = .validation
            })
        }
    }
    
    var proccessRewardModal: some View {
        VStack(alignment: .leading, spacing: FHKSpace.space08) {
            
            Text(viewModel.viewState.titleHowReceiveReward)
                .font(.PangramSans.bold(FHKSize.size20))
                .foregroundColor(FHKColor.indigo)
                .padding(.top)
            
            HStack(spacing: FHKSize.size08) {
                FHKRewardTypeView(value: "\(task.timeGranted)",
                                  type: .time)
                Text("/")
                    .font(.PangramSans.bold(FHKSize.size24))
                    .foregroundColor(FHKColor.indigo)
                
                FHKRewardTypeView(value: "\(task.coinsGranted)",
                                  type: .coins)
            }
            
            FHKRadioGroupField(
                title: "",
                options: viewModel.viewState.rewardsOptions,
                selection: $viewModel.viewState.selectedRewardType,
                onSelectionChanged: { _ in }
            )
            .padding(.bottom)
            
            VStack {
                
                FHKButtonPrimary(title: viewModel.viewState.titleSendSavings,
                                 state: .enabled,
                                 mode: .glass(.clearWithInteractive),
                                 action: {
                    let rewardType = viewModel.viewState.selectedRewardType ?? .coins
                    
                    goToCollectReward(rewardType, .sendToSavings)
                })
                
                FHKButtonPrimary(title: viewModel.viewState.titleChangeRewards,
                                 state: .enabled,
                                 mode: .glass(.clearWithInteractive),
                                 action: {
                    let rewardType = viewModel.viewState.selectedRewardType ?? .coins
                    goToCollectReward(rewardType, .changeByRewards)
                })
                
                FHKButtonPrimary(title: viewModel.viewState.titleAssignMyGoals,
                                 state: .enabled,
                                 mode: .glass(.clearWithInteractive),
                                 action: {
                    let rewardType = viewModel.viewState.selectedRewardType ?? .coins
                    goToCollectReward(rewardType, .assignToGoal)
                })
            }
        }
    }
    
    
    private func goToCollectReward(_ workType: FHKWorkType, _ destinationType: FHKRewardDestinationType) {
        let params = FHKRewardPrepareChangeParams(memberId: member.identificationUUID,
                                                  parentEmail: viewModel.viewState.parentEmail,
                                                  task: task,
                                                  workType: workType,
                                                  destinationType: destinationType
        )
        viewModel.fhkModal.dismiss()
        router.navigate(to: .collectReward(params: params.asPayload,
                                           memberEntity: member.asPayload))
    }
}

// Para ver unicamente la pantalla
#Preview("Design / Isolated UI") {
    FHKPreview {
        FHKTaskStartScreen(task: FHKCreateTaskEntity.previewItem,
                           member: FHKMemberEntity.previewItem)
            .withPreviewRouter()
    }
}
