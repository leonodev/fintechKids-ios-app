//
//  FHKGoalListScreen.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 21/9/26.
//

import SwiftUI
import FHKCore
import FHKDesignSystem
import FLibUtils
import FHKDomain

public struct FHKGoalListScreen: View {
    @State private var viewModel: FHKGoalListScreenVM
    @Router private var router: NavigationRouter<RoutesDestination>
    
    public init() {
        self._viewModel = State(initialValue: FHKGoalListScreenVM())
    }
    
    public var body: some View {
        FHKScreenContainer(
            headerContent: {
                Text(viewModel.viewState.goalListTitle)
            },
            content: {
                switch viewModel.viewState.goalListState {
                    
                case .empty:
                    emptyView
                    
                case .loading:
                    loadingView
                    
                case .finish, .loaded:
                    loadedView
                }
            }
        )
        .observeLanguage()
        .onAppear {
            Task {
                // Upon entering the screen, we let the repository decide (cache vs back)
                await viewModel.action(.fetchGoals(force: false))
            }
        }
    }

    var emptyView: some View {
        ScrollView {
            VStack(spacing: FHKSpace.space24) {
                Spacer()

                VStack(spacing: FHKSpace.space16) {
                    Image(systemName: "figure.2.and.child.holdinghands")
                        .font(.system(size: 40, weight: .medium))
                        .foregroundStyle(Color.gray.opacity(0.55))
                        .padding(.bottom, FHKSpace.space16)

                    VStack(spacing: FHKSpace.space08) {
                        Text(viewModel.viewState.goalsEmptyCreateHint)
                            .font(.subheadline)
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

                    buttonCreteGoal
                        .padding(25)
                }
            }
            .padding(.bottom, FHKSpace.space24)
            .frame(maxWidth: .infinity)
            .containerRelativeFrame(.vertical)
        }
        .refreshable {
            await viewModel.action(.fetchGoals(force: true))
        }
    }
    
    var loadingView: some View {
        LoadingView(msn: viewModel.viewState.msnLoading)
    }
    
    var loadedView: some View {
        ZStack(alignment: .bottomTrailing) {
            ScrollView {
                LazyVStack(alignment: .center, spacing: 0) {
                    ForEach(viewModel.viewState.goalParentList) { goal in
                        CardView { _ in
                            print("Navegando a ....: ")
                        } content: {
                            VStack(alignment: .leading) {
                                DescriptionCardView(title: goal.name.uppercased(), description: "")
                                
                                ZStack(alignment: .topTrailing) {
                                    HStack(spacing: 0) {
                                        Spacer()
                                        LottieView(animationName: viewModel.viewState.getLottieAnimation(measureType: goal.measureType),
                                                   loopMode: .playOnce,
                                                   contentMode: .topLeft)
                                        .frame(width: 200,
                                               height: viewModel.viewState.getHeightImageCard(measureType: goal.measureType))
                                    }
                                    .padding(.top, -100)
                                    .padding(.trailing, -100)
                                    
                                    VStack(alignment: .leading) {
                                        Text("\(goal.value)")
                                            .font(.PangramSans.bold(FHKSize.size24))
                                            .foregroundColor(FHKColor.warning)
                                        
                                        Text("\(goal.measureType.capitalized)")
                                            .font(.PangramSans.bold(FHKSize.size24))
                                            .foregroundColor(FHKColor.indigo.opacity(0.7))
                                        
                                        Text(viewModel.viewState.getMassageGoalCard(measureType: goal.measureType))
                                            .font(.PangramSans.bold(FHKSize.size16))
                                            .foregroundColor(FHKColor.gray)
                                            .padding(.top, 8)
                                    }
                                    .padding(.top, 16)
                                }
                            }
                        }
                        .padding()
                    }
                }
                //.padding(.top)
            }
            .refreshable {
                await viewModel.action(.fetchGoals(force: true))
            }
            
            buttonCreteGoal
                .padding(25)
        }
    }
    
    var buttonCreteGoal: some View {
        Button {
            router.navigate(to: .createGoals)
        } label: {
            FHKButtomPlus()
        }
    }
}

// Para ver unicamente la pantalla
#Preview("Design / Isolated UI") {
    FHKPreview {
        FHKGoalListScreen()
            .withPreviewRouter()
    }
}

// Para probar el flujo de navegación y la interacción real
#Preview("Navigation / Full Flow") {
    FHKPreview {
        AppNavigationContainer {
            FHKGoalListScreen()
        }
    }
}
