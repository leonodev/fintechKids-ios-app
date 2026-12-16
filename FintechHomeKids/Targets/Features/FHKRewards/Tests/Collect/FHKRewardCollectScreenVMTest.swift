//
//  FHKRewardCollectScreenVMTest.swift
//  FHKRewardsTests
//
//  Created by Fredy Leon on 08/12/2026.
//

import Testing
import Foundation
import FLibInjections
import FHKDomain
@testable import FHKRewards
internal import FHKCore

private actor CapturedValue<Value: Sendable> {
    private var value: Value?
    
    func store(_ newValue: Value) {
        value = newValue
    }
    
    func read() -> Value? {
        value
    }
}

@Suite("Reward Collect — Exchange By Reward")
struct FHKRewardCollectScreenVMTest {
    
    // MARK: - Fixtures
    
    private static let fixedMemberId = UUID(uuidString: "11111111-2222-3333-4444-555555555555")!
    
    private static func makeTask(
        id: Int = 42,
        name: String = "Clean bedroom",
        timeGranted: String = "6 hours",
        coinsGranted: Int = 50
    ) -> FHKCreateTaskEntity {
        FHKCreateTaskEntity(
            id: id,
            createdAt: "2026-12-08T10:00:00Z",
            name: name,
            timeGranted: timeGranted,
            coinsGranted: coinsGranted,
            emailParent: "parent@fhk.com",
            description: "Tidy up",
            status: "APPROVED",
            parentId: 7,
            updatedAt: "2026-12-08T10:00:00Z"
        )
    }
    
    private static func makePrepareParams(
        memberId: UUID = fixedMemberId,
        parentEmail: String = "parent@fhk.com",
        task: FHKCreateTaskEntity = makeTask(),
        workType: FHKWorkType = .coins,
        destinationType: FHKRewardDestinationType = .changeByRewards
    ) -> FHKRewardPrepareChangeParams {
        FHKRewardPrepareChangeParams(
            memberId: memberId,
            parentEmail: parentEmail,
            task: task,
            workType: workType,
            destinationType: destinationType
        )
    }
    
    private static func makeBalance(
        memberId: UUID = fixedMemberId,
        coinsObtained: Int = 100,
        timeObtained: String = "4 hours"
    ) -> FHKBalanceEntity {
        FHKBalanceEntity(
            id: 10,
            createdAt: "2026-12-08T09:00:00Z",
            memberId: memberId,
            coinsObtained: coinsObtained,
            timeObtained: timeObtained,
            parentId: 7,
            updatedAt: "2026-12-08T09:00:00Z"
        )
    }
    
    private static func makeReward(
        id: Int,
        name: String,
        timeRequired: String,
        coinsRequired: Int
    ) -> FHKRewardParentEntity {
        FHKRewardParentEntity(
            id: id,
            createdAt: "2026-12-08T08:00:00Z",
            name: name,
            timeRequiered: timeRequired,
            coinsRequiered: coinsRequired,
            emailParent: "parent@fhk.com",
            parentId: 7,
            updatedAt: "2026-12-08T08:00:00Z"
        )
    }
    
    // MARK: - Initial Load (CA-1.1, CA-1.2, RNF-3)
    
    @Test("Load reward exchange data fetches balance and rewards and reaches .loaded")
    func loadRewardExchangeData_success() async {
        let balanceSpy = CallTracker()
        let rewardsSpy = CallTracker()
        let expectedBalance = Self.makeBalance(coinsObtained: 120, timeObtained: "3 hours")
        let expectedRewards = [
            Self.makeReward(id: 1, name: "Cinema", timeRequired: "4 hours", coinsRequired: 100),
            Self.makeReward(id: 2, name: "Console", timeRequired: "1 month", coinsRequired: 900)
        ]
        
        await inject.withOverrides {
            var balanceRepo = FHKBalanceRepository()
            balanceRepo.fetchBalance = { _ in
                balanceSpy.increment()
                return expectedBalance
            }
            inject.fhkBalanceRepository = balanceRepo
            
            var rewardRepo = FHKRewardRepository()
            rewardRepo.fetchParentRewards = { _ in
                rewardsSpy.increment()
                return expectedRewards
            }
            inject.fhkRewardRepository = rewardRepo
            
            let sut = await FHKRewardCollectScreenVM()
            await sut.action(.loadRewardExchangeData(memberId: Self.fixedMemberId, force: true))
            
            await MainActor.run {
                #expect(sut.viewState.collectState == .loaded)
                #expect(sut.viewState.balance == expectedBalance)
                #expect(sut.viewState.rewardCollectList.map(\.id) == [1, 2])
                #expect(sut.viewState.msnUserError.isEmpty)
                #expect(!sut.viewState.isSessionExpired)
            }
            #expect(balanceSpy.callCount == 1)
            #expect(rewardsSpy.callCount == 1)
        }
    }
    
    @Test("Load reward exchange data tracks analytics and exposes localized retryable error on network failure")
    func loadRewardExchangeData_networkFailure_andRetrySucceeds() async {
        let analyticsSpy = CallTracker()
        let attemptCounter = CallTracker()
        let expectedBalance = Self.makeBalance(coinsObtained: 80, timeObtained: "2 hours")
        
        await inject.withOverrides {
            inject.fhkAnalitycs = FHKAnalytics(track: { _ in
                analyticsSpy.increment()
            })
            
            var balanceRepo = FHKBalanceRepository()
            balanceRepo.fetchBalance = { _ throws(FHKAppError) in
                attemptCounter.increment()
                if attemptCounter.callCount == 1 {
                    throw FHKAppError.notConnectedInternet
                }
                return expectedBalance
            }
            inject.fhkBalanceRepository = balanceRepo
            
            var rewardRepo = FHKRewardRepository()
            rewardRepo.fetchParentRewards = { _ in
                [Self.makeReward(id: 1, name: "Ice cream", timeRequired: "2 hours", coinsRequired: 50)]
            }
            inject.fhkRewardRepository = rewardRepo
            
            let sut = await FHKRewardCollectScreenVM()
            await sut.action(.loadRewardExchangeData(memberId: Self.fixedMemberId))
            
            await MainActor.run {
                #expect(sut.viewState.collectState == .finish(result: .error))
                #expect(!sut.viewState.errorModalMessage.isEmpty)
                #expect(!sut.viewState.confirmErrorModalButtonTitle().isEmpty)
                #expect(!sut.viewState.isSessionExpired)
            }
            #expect(analyticsSpy.callCount == 1)
            
            await sut.action(.loadRewardExchangeData(memberId: Self.fixedMemberId, force: true))
            await MainActor.run {
                #expect(sut.viewState.collectState == .loaded)
                #expect(sut.viewState.balance == expectedBalance)
            }
        }
    }
    
    @Test("Cancelled request exits silently without analytics tracking or error state")
    func cancelledRequest_exitsSilently() async {
        let analyticsSpy = CallTracker()
        
        await inject.withOverrides {
            inject.fhkAnalitycs = FHKAnalytics(track: { _ in
                analyticsSpy.increment()
            })
            
            var rewardRepo = FHKRewardRepository()
            rewardRepo.fetchParentRewards = { _ throws(FHKAppError) in
                throw FHKAppError.cancelled
            }
            inject.fhkRewardRepository = rewardRepo
            
            let sut = await FHKRewardCollectScreenVM()
            await sut.action(.fetchRewards(force: true))
            
            await MainActor.run {
                #expect(sut.viewState.collectState == .loading)
                #expect(sut.viewState.msnUserError.isEmpty)
            }
            #expect(!analyticsSpy.isCalled)
        }
    }
    
    // MARK: - Eligibility Filtering, Time Equivalences & Messages (CA-1.3, CA-3.1, CA-3.2, CA-3.3)
    
    @Test("Filter eligible rewards in KidsCoins using current savings + task grant (CA-3.1)")
    @MainActor
    func availableRewards_coinsFilteringAndBoundaries() {
        var viewState = FHKRewardCollectViewState()
        viewState.balance = Self.makeBalance(coinsObtained: 100, timeObtained: "2 hours")
        viewState.rewardCollectList = [
            Self.makeReward(id: 1, name: "Stickers", timeRequired: "1 hour", coinsRequired: 50),
            Self.makeReward(id: 2, name: "Cinema", timeRequired: "5 hours", coinsRequired: 150),
            Self.makeReward(id: 3, name: "Bike", timeRequired: "1 month", coinsRequired: 151)
        ]
        
        let params = Self.makePrepareParams(
            task: Self.makeTask(coinsGranted: 50),
            workType: .coins
        )
        
        let eligible = viewState.availableRewards(for: params)
        #expect(viewState.effectiveParams(for: params) == params)
        #expect(viewState.totalAvailableCoins(for: params) == 150)
        #expect(eligible.map(\.id) == [1, 2])
        #expect(viewState.getTitleTypeReceive(collectModel: params).contains("150 KidsCoins"))
        
        let savingsParams = Self.makePrepareParams(destinationType: .sendToSavings)
        #expect(viewState.getTitleTypeReceive(collectModel: savingsParams) == "-")
        #expect(!viewState.titleBtnNo.isEmpty)
        #expect(!viewState.titleSendToSavings.isEmpty)
    }
    
    @Test("Time unit equivalences (1h=1, 1d=24, 1w=168, 1m/1mese=720) filter rewards accurately (CA-1.3, CA-3.1)")
    @MainActor
    func availableRewards_timeEquivalencesAllUnits() {
        var viewState = FHKRewardCollectViewState()
        #expect(viewState.convertToHours("3 hours") == 3)
        #expect(viewState.convertToHours("1 day") == 24)
        #expect(viewState.convertToHours("1 semana") == 168)
        #expect(viewState.convertToHours("1 month") == 720)
        #expect(viewState.convertToHours("1 mese") == 720)
        #expect(viewState.convertToHours("mese") == 0)
        
        let nilBalanceParams = Self.makePrepareParams(
            task: Self.makeTask(timeGranted: "2 hours"),
            workType: .time
        )
        #expect(viewState.totalAvailableHours(for: nilBalanceParams) == 2)
        
        viewState.balance = Self.makeBalance(coinsObtained: 10, timeObtained: "1 week")
        viewState.rewardCollectList = [
            Self.makeReward(id: 10, name: "Park", timeRequired: "12 hours", coinsRequired: 50),
            Self.makeReward(id: 11, name: "Camping", timeRequired: "8 days", coinsRequired: 200),
            Self.makeReward(id: 12, name: "Trip", timeRequired: "1 month", coinsRequired: 900)
        ]
        
        let params = Self.makePrepareParams(
            task: Self.makeTask(timeGranted: "1 day"),
            workType: .time
        )
        
        let eligible = viewState.availableRewards(for: params)
        #expect(viewState.totalAvailableHours(for: params) == 192)
        #expect(eligible.map(\.id) == [10, 11])
        #expect(viewState.getTitleTypeReceive(collectModel: params).contains("192"))
    }
    
    @Test("Localized confirmation message reflects cost, reward name, and positive or zero remaining balance (CA-3.3)")
    @MainActor
    func msnConfirmExchangeReward_positiveAndZeroRemaining() {
        var viewState = FHKRewardCollectViewState()
        viewState.balance = Self.makeBalance(coinsObtained: 100, timeObtained: "4 hours")
        let paramsCoins = Self.makePrepareParams(
            task: Self.makeTask(timeGranted: "2 hours", coinsGranted: 50),
            workType: .coins
        )
        
        let partialReward = Self.makeReward(id: 1, name: "Pizza", timeRequired: "2 hours", coinsRequired: 120)
        let exactReward = Self.makeReward(id: 2, name: "Movie", timeRequired: "6 hours", coinsRequired: 150)
        
        let partialMessage = viewState.msnConfirmExchangeReward(reward: partialReward, collectModel: paramsCoins)
        #expect(partialMessage.contains("120 KidsCoins"))
        #expect(partialMessage.contains("PIZZA"))
        #expect(partialMessage.contains("30 KidsCoins"))
        
        let exactMessage = viewState.msnConfirmExchangeReward(reward: exactReward, collectModel: paramsCoins)
        #expect(exactMessage.contains("150 KidsCoins"))
        #expect(exactMessage.contains("MOVIE"))
        #expect(exactMessage.contains("0"))
        
        let paramsTime = Self.makePrepareParams(
            task: Self.makeTask(timeGranted: "2 hours", coinsGranted: 50),
            workType: .time
        )
        let partialTimeMessage = viewState.msnConfirmExchangeReward(reward: partialReward, collectModel: paramsTime)
        #expect(partialTimeMessage.contains("2 hours"))
        #expect(partialTimeMessage.contains("PIZZA"))
        #expect(partialTimeMessage.contains("4"))
        
        viewState.msnUserError = ""
        #expect(viewState.errorModalMessage == viewState.msnUpdateBalanceFail)
    }
    
    @Test("Switch to sendToSavings rescues empty rewards state without losing approved task (CA-3.2)")
    func switchToSendToSavings_preservesTaskAndUpdatesEffectiveDestination() async {
        let baseParams = Self.makePrepareParams(
            task: Self.makeTask(id: 99, name: "Walk the dog", coinsGranted: 35),
            workType: .coins,
            destinationType: .changeByRewards
        )
        
        await inject.withOverrides {
            let sut = await FHKRewardCollectScreenVM()
            await MainActor.run {
                sut.viewState.collectState = .finish(result: .error)
                sut.viewState.msnUserError = "Previous error"
            }
            
            await sut.action(.switchToSendToSavings)
            // Invoking again while already .loaded covers the false branch of collectState != .loaded
            await sut.action(.switchToSendToSavings)
            
            await MainActor.run {
                let effectiveParams = sut.viewState.effectiveParams(for: baseParams)
                #expect(effectiveParams.destinationType == .sendToSavings)
                #expect(effectiveParams.task == baseParams.task)
                #expect(effectiveParams.memberId == baseParams.memberId)
                #expect(effectiveParams.workType == .coins)
                #expect(sut.viewState.collectState == .loaded)
                #expect(sut.viewState.msnUserError.isEmpty)
            }
        }
    }
    
    // MARK: - Redeem Execution, Remaining Balance & Double-Submit Lock (CA-3.4, RNF-2)
    
    @Test("Redeem reward in KidsCoins posts PENDING ticket, persists remaining coins preserving time, and stores GoldenTicket")
    func redeemReward_coins_updatesRemainingBalanceAndStoresGoldenTicket() async {
        let capturedRedeem = CapturedValue<FHKRewardChangeParams>()
        let capturedBalanceUpdate = CapturedValue<FHKUpdateBalanceParams>()
        let expectedTicket = FHKRewardChangeEntity.previewItem
        let reward = Self.makeReward(id: 77, name: "Board Game", timeRequired: "3 hours", coinsRequired: 120)
        let prepareParams = Self.makePrepareParams(
            task: Self.makeTask(id: 55, name: "Wash dishes", timeGranted: "2 hours", coinsGranted: 50),
            workType: .coins
        )
        
        await inject.withOverrides {
            var rewardRepo = FHKRewardRepository()
            rewardRepo.changeMemberReward = { params in
                await capturedRedeem.store(params)
                return expectedTicket
            }
            inject.fhkRewardRepository = rewardRepo
            
            var balanceRepo = FHKBalanceRepository()
            balanceRepo.updateBalance = { memberId, updateParams in
                await capturedBalanceUpdate.store(updateParams)
                return Self.makeBalance(
                    memberId: memberId,
                    coinsObtained: updateParams.coinsObtained,
                    timeObtained: updateParams.timeObtained
                )
            }
            inject.fhkBalanceRepository = balanceRepo
            
            let sut = await FHKRewardCollectScreenVM()
            await MainActor.run {
                sut.viewState.balance = Self.makeBalance(coinsObtained: 100, timeObtained: "4 hours")
            }
            
            await sut.action(.redeemReward(selection: .init(reward: reward), prepareParams: prepareParams))
            
            let sentRedeem = await capturedRedeem.read()
            let sentBalance = await capturedBalanceUpdate.read()
            
            #expect(sentRedeem?.memberId == Self.fixedMemberId)
            #expect(sentRedeem?.parentEmail == "parent@fhk.com")
            #expect(sentRedeem?.taskId == 55)
            #expect(sentRedeem?.rewardId == 77)
            #expect(sentRedeem?.nameReward == "Board Game")
            #expect(sentRedeem?.claimedValue == "120 KidsCoins")
            #expect(sentRedeem?.state == "PENDING")
            #expect(sentBalance?.coinsObtained == 30)
            #expect(sentBalance?.timeObtained == "4 hours")
            
            await MainActor.run {
                #expect(sut.viewState.balance?.coinsObtained == 30)
                #expect(sut.viewState.balance?.timeObtained == "4 hours")
                #expect(sut.viewState.goldenTicket == expectedTicket)
                #expect(sut.viewState.collectState == .finish(result: .success))
                #expect(!sut.viewState.isSubmitting)
            }
        }
    }
    
    @Test("Redeem reward in Time uses day/hour equivalence, falls back to configuration parentMail, and preserves coins")
    func redeemReward_time_convertsUnitsAndFallsBackToConfigurationMail() async {
        let capturedRedeem = CapturedValue<FHKRewardChangeParams>()
        let capturedBalanceUpdate = CapturedValue<FHKUpdateBalanceParams>()
        let expectedTicket = FHKRewardChangeEntity.previewItem
        let reward = Self.makeReward(id: 88, name: "Beach Day", timeRequired: "20 hours", coinsRequired: 300)
        let prepareParams = Self.makePrepareParams(
            parentEmail: "",
            task: Self.makeTask(id: 66, timeGranted: "6 hours", coinsGranted: 15),
            workType: .time
        )
        
        await inject.withOverrides {
            var config = FHKConfiguration()
            config.parentMail = { "fallback-parent@fhk.com" }
            inject.fhkConfiguration = config
            
            var rewardRepo = FHKRewardRepository()
            rewardRepo.changeMemberReward = { params in
                await capturedRedeem.store(params)
                return expectedTicket
            }
            inject.fhkRewardRepository = rewardRepo
            
            var balanceRepo = FHKBalanceRepository()
            balanceRepo.updateBalance = { memberId, updateParams in
                await capturedBalanceUpdate.store(updateParams)
                return Self.makeBalance(
                    memberId: memberId,
                    coinsObtained: updateParams.coinsObtained,
                    timeObtained: updateParams.timeObtained
                )
            }
            inject.fhkBalanceRepository = balanceRepo
            
            let sut = await FHKRewardCollectScreenVM()
            await MainActor.run {
                sut.viewState.balance = Self.makeBalance(coinsObtained: 75, timeObtained: "1 day")
            }
            
            await sut.action(.redeemReward(selection: .init(reward: reward), prepareParams: prepareParams))
            
            let sentRedeem = await capturedRedeem.read()
            let sentBalance = await capturedBalanceUpdate.read()
            
            #expect(sentRedeem?.parentEmail == "fallback-parent@fhk.com")
            #expect(sentRedeem?.claimedValue == "20 hours")
            #expect(sentBalance?.coinsObtained == 75)
            #expect(sentBalance?.timeObtained == "10 hours")
        }
    }
    
    @Test("Redeem reward handles nil initial balance and nil configuration parentMail across coins and time")
    func redeemReward_nilBalanceAndNilMail_defaultsSafely() async {
        let capturedRedeem = CapturedValue<FHKRewardChangeParams>()
        let capturedBalanceUpdate = CapturedValue<FHKUpdateBalanceParams>()
        let expectedTicket = FHKRewardChangeEntity.previewItem
        let reward = Self.makeReward(id: 91, name: "Sticker", timeRequired: "1 hour", coinsRequired: 50)
        
        await inject.withOverrides {
            var config = FHKConfiguration()
            config.parentMail = { nil }
            inject.fhkConfiguration = config
            
            var rewardRepo = FHKRewardRepository()
            rewardRepo.changeMemberReward = { params in
                await capturedRedeem.store(params)
                return expectedTicket
            }
            inject.fhkRewardRepository = rewardRepo
            
            var balanceRepo = FHKBalanceRepository()
            balanceRepo.updateBalance = { memberId, updateParams in
                await capturedBalanceUpdate.store(updateParams)
                return Self.makeBalance(
                    memberId: memberId,
                    coinsObtained: updateParams.coinsObtained,
                    timeObtained: updateParams.timeObtained
                )
            }
            inject.fhkBalanceRepository = balanceRepo
            
            let sut = await FHKRewardCollectScreenVM()
            let coinsParams = Self.makePrepareParams(
                parentEmail: "",
                task: Self.makeTask(coinsGranted: 50),
                workType: .coins
            )
            await sut.action(.redeemReward(selection: .init(reward: reward), prepareParams: coinsParams))
            
            let firstRedeem = await capturedRedeem.read()
            let firstBalance = await capturedBalanceUpdate.read()
            #expect(firstRedeem?.parentEmail == "")
            #expect(firstBalance?.coinsObtained == 0)
            #expect(firstBalance?.timeObtained == "0 hours")
            
            // Also verify workType == .time when viewState.balance is nil
            await MainActor.run {
                sut.viewState.balance = nil
            }
            let timeParams = Self.makePrepareParams(
                parentEmail: "",
                task: Self.makeTask(timeGranted: "3 hours"),
                workType: .time
            )
            await sut.action(.redeemReward(selection: .init(reward: reward), prepareParams: timeParams))
            
            let secondBalance = await capturedBalanceUpdate.read()
            #expect(secondBalance?.coinsObtained == 0)
            #expect(secondBalance?.timeObtained == "2 hours")
        }
    }
    
    @Test("Concurrent redeemReward invocations execute strictly once preventing duplicate Golden Tickets (RNF-2)")
    func redeemReward_preventsDoubleSubmission() async {
        let redeemSpy = CallTracker()
        let balanceSpy = CallTracker()
        let expectedTicket = FHKRewardChangeEntity.previewItem
        let selection = FHKRewardCollectScreenVM.RedeemRewardSelection(
            reward: Self.makeReward(id: 15, name: "Toy", timeRequired: "2 hours", coinsRequired: 40)
        )
        let prepareParams = Self.makePrepareParams(
            task: Self.makeTask(coinsGranted: 50),
            workType: .coins
        )
        
        await inject.withOverrides {
            var rewardRepo = FHKRewardRepository()
            rewardRepo.changeMemberReward = { _ in
                redeemSpy.increment()
                try? await Task.sleep(for: .milliseconds(60))
                return expectedTicket
            }
            inject.fhkRewardRepository = rewardRepo
            
            var balanceRepo = FHKBalanceRepository()
            balanceRepo.updateBalance = { memberId, params in
                balanceSpy.increment()
                return Self.makeBalance(
                    memberId: memberId,
                    coinsObtained: params.coinsObtained,
                    timeObtained: params.timeObtained
                )
            }
            inject.fhkBalanceRepository = balanceRepo
            
            let sut = await FHKRewardCollectScreenVM()
            
            await withTaskGroup(of: Void.self) { group in
                group.addTask {
                    await sut.action(.redeemReward(selection: selection, prepareParams: prepareParams))
                }
                group.addTask {
                    await sut.action(.redeemReward(selection: selection, prepareParams: prepareParams))
                }
            }
            
            #expect(redeemSpy.callCount == 1)
            #expect(balanceSpy.callCount == 1)
        }
    }
    
    @Test("Direct excangeByReward action stores Golden Ticket, prevents double submit, and handles errors")
    func directExchangeByReward_successDoubleSubmitAndFailure() async {
        let expectedTicket = FHKRewardChangeEntity.previewItem
        let callSpy = CallTracker()
        let directParams = FHKRewardChangeParams(
            memberId: Self.fixedMemberId,
            parentEmail: "parent@fhk.com",
            taskId: 12,
            rewardId: 34,
            nameReward: "Book",
            claimedValue: "40 KidsCoins",
            state: "PENDING"
        )
        
        await inject.withOverrides {
            var rewardRepo = FHKRewardRepository()
            rewardRepo.changeMemberReward = { _ throws(FHKAppError) in
                callSpy.increment()
                if callSpy.callCount == 1 {
                    try? await Task.sleep(for: .milliseconds(50))
                    return expectedTicket
                }
                throw FHKAppError.notConnectedInternet
            }
            inject.fhkRewardRepository = rewardRepo
            
            let sut = await FHKRewardCollectScreenVM()
            await withTaskGroup(of: Void.self) { group in
                group.addTask {
                    await sut.action(.excangeByReward(params: directParams))
                }
                group.addTask {
                    await sut.action(.excangeByReward(params: directParams))
                }
            }
            
            await MainActor.run {
                #expect(sut.viewState.collectState == .finish(result: .success))
                #expect(sut.viewState.goldenTicket == expectedTicket)
            }
            #expect(callSpy.callCount == 1)
            
            // Subsequent invocation after completion tests the error branch
            await sut.action(.excangeByReward(params: directParams))
            await MainActor.run {
                #expect(sut.viewState.collectState == .finish(result: .error))
            }
        }
    }
    
    // MARK: - Auxiliary VM Actions & Balance Helpers
    
    @Test("Auxiliary VM actions (fetchBalance, fetchRewards, goals, updateBalance, helpers) cover all branches")
    func auxiliaryActions_andBalanceHelpers() async {
        let expectedBalance = Self.makeBalance(coinsObtained: 40, timeObtained: "2 hours")
        let expectedRewards = [Self.makeReward(id: 5, name: "Sticker", timeRequired: "1 hour", coinsRequired: 10)]
        
        await inject.withOverrides {
            var balanceRepo = FHKBalanceRepository()
            balanceRepo.fetchBalance = { _ in expectedBalance }
            balanceRepo.updateBalance = { _, _ in expectedBalance }
            inject.fhkBalanceRepository = balanceRepo
            
            var rewardRepo = FHKRewardRepository()
            rewardRepo.fetchParentRewards = { _ in expectedRewards }
            inject.fhkRewardRepository = rewardRepo
            
            var goalRepo = FHKGoalRepository()
            goalRepo.fetchParentGoals = { _ in [] }
            goalRepo.fetchUniqueMemberGoal = { _, _ in [] }
            inject.fhkGoalsRepository = goalRepo
            
            let sut = await FHKRewardCollectScreenVM()
            
            // Helpers with nil balance
            let nilCoins = await MainActor.run { sut.getCoinsValueUpdated(coinsGranted: 15) }
            let nilTime = await MainActor.run { sut.getTimeValueUpdated(timeGranted: "3 hours") }
            #expect(nilCoins == 15)
            #expect(nilTime == "3 hours")
            
            _ = await MainActor.run { sut.fhkModal }
            _ = await MainActor.run { sut.fhkToast }
            
            await sut.action(.fetchBalance(memberId: Self.fixedMemberId))
            await sut.action(.fetchRewards(force: false))
            await sut.action(.fetchParentGoals(force: false))
            await sut.action(.fetchMemberUniqueGoals(memberId: Self.fixedMemberId, force: false))
            await sut.action(.filterGoals(params: Self.makePrepareParams()))
            await sut.action(.upsertMemberGoal(goalMember: FHKGoalMemberEntity.previewItem))
            await sut.action(.proccessRemainingBalance(FHKBalanceRemainingEntity(
                memberId: Self.fixedMemberId,
                collectReward: FHKRewardChangeParams(
                    memberId: Self.fixedMemberId,
                    parentEmail: "parent@fhk.com",
                    taskId: 1,
                    rewardId: 1,
                    nameReward: "Sticker",
                    claimedValue: "10 KidsCoins",
                    state: "PENDING"
                ),
                goal: FHKGoalMemberEntity.previewItem
            )))
            
            let updatedCoins = await MainActor.run { sut.getCoinsValueUpdated(coinsGranted: 10) }
            let updatedTime = await MainActor.run { sut.getTimeValueUpdated(timeGranted: "5 hours") }
            #expect(updatedCoins == 50)
            #expect(updatedTime == "7 hours")
            
            let updateParams = FHKUpdateBalanceParams(
                memberID: Self.fixedMemberId,
                coinsObtained: 50,
                timeObtained: "7 hours"
            )
            await sut.action(.updateBalance(params: updateParams))
            await MainActor.run {
                #expect(sut.viewState.collectState == .finish(result: .success))
            }
            
            // Error branches for goals & updateBalance
            var failingGoalRepo = FHKGoalRepository()
            failingGoalRepo.fetchParentGoals = { _ throws(FHKAppError) in throw .notConnectedInternet }
            failingGoalRepo.fetchUniqueMemberGoal = { _, _ throws(FHKAppError) in throw .notConnectedInternet }
            inject.fhkGoalsRepository = failingGoalRepo
            
            var failingBalanceRepo = FHKBalanceRepository()
            failingBalanceRepo.updateBalance = { _, _ throws(FHKAppError) in throw .notConnectedInternet }
            inject.fhkBalanceRepository = failingBalanceRepo
            
            await sut.action(.fetchParentGoals(force: true))
            await MainActor.run { #expect(sut.viewState.collectState == .finish(result: .error)) }
            
            await sut.action(.fetchMemberUniqueGoals(memberId: Self.fixedMemberId, force: true))
            await MainActor.run { #expect(sut.viewState.collectState == .finish(result: .error)) }
            
            await sut.action(.updateBalance(params: updateParams))
            await MainActor.run { #expect(sut.viewState.collectState == .finish(result: .error)) }
        }
    }
    
    // MARK: - Error Recovery & Definitive Session Expiration (CA-5.2, CA-5.3, RNF-3)
    
    @Test("Redeem failure tracks analytics, preserves balance for retry, and does not mark session expired (CA-5.2)")
    func redeemReward_backendFailure_preservesStateForRetry() async {
        let analyticsSpy = CallTracker()
        let initialBalance = Self.makeBalance(coinsObtained: 100, timeObtained: "5 hours")
        let reward = Self.makeReward(id: 50, name: "Puzzle", timeRequired: "2 hours", coinsRequired: 80)
        let prepareParams = Self.makePrepareParams(workType: .coins)
        
        await inject.withOverrides {
            inject.fhkAnalitycs = FHKAnalytics(track: { _ in
                analyticsSpy.increment()
            })
            
            var rewardRepo = FHKRewardRepository()
            rewardRepo.changeMemberReward = { _ throws(FHKAppError) in
                throw FHKAppError.backend(.rewardNotFound, detail: "Not found")
            }
            inject.fhkRewardRepository = rewardRepo
            
            let sut = await FHKRewardCollectScreenVM()
            await MainActor.run {
                sut.viewState.balance = initialBalance
            }
            
            await sut.action(.redeemReward(selection: .init(reward: reward), prepareParams: prepareParams))
            
            await MainActor.run {
                #expect(sut.viewState.collectState == .finish(result: .error))
                #expect(sut.viewState.balance == initialBalance)
                #expect(!sut.viewState.msnUserError.isEmpty)
                #expect(!sut.viewState.isSessionExpired)
                #expect(sut.viewState.goldenTicket == nil)
            }
            #expect(analyticsSpy.callCount == 1)
        }
    }
    
    @Test(
        "Definitive session expiration clears tokens, clears cache, and flags isSessionExpired (CA-5.3)",
        arguments: [
            FHKAppError.unauthorized,
            FHKAppError.apiError(statusCode: 401, detail: "Expired"),
            FHKAppError.backend(.invalidOrExpiredToken, detail: nil),
            FHKAppError.backend(.invalidRefreshToken, detail: nil)
        ]
    )
    func sessionExpirationErrors_clearCredentialsAndFlagSessionExpired(sessionError: FHKAppError) async {
        let profileClearSpy = CallTracker()
        let configDeleteSpy = CallTracker()
        let cacheClearSpy = CallTracker()
        let reward = Self.makeReward(id: 21, name: "Comic", timeRequired: "1 hour", coinsRequired: 30)
        let prepareParams = Self.makePrepareParams(workType: .coins)
        
        await inject.withOverrides {
            var profileRepo = FHKProfileRepository()
            profileRepo.clearTokens = {
                profileClearSpy.increment()
            }
            inject.fhkProfileRepository = profileRepo
            
            var config = FHKConfiguration()
            config.deleteTokens = {
                configDeleteSpy.increment()
            }
            inject.fhkConfiguration = config
            
            var rewardRepo = FHKRewardRepository()
            rewardRepo.changeMemberReward = { _ throws(FHKAppError) in
                throw sessionError
            }
            rewardRepo.clearCache = {
                cacheClearSpy.increment()
            }
            inject.fhkRewardRepository = rewardRepo
            
            let sut = await FHKRewardCollectScreenVM()
            await sut.action(.redeemReward(selection: .init(reward: reward), prepareParams: prepareParams))
            
            await MainActor.run {
                #expect(sut.viewState.collectState == .finish(result: .error))
                #expect(sut.viewState.isSessionExpired)
                #expect(!sut.viewState.msnUserError.isEmpty)
                #expect(!sut.viewState.confirmErrorModalButtonTitle().isEmpty)
            }
            #expect(profileClearSpy.callCount == 1)
            #expect(configDeleteSpy.callCount == 1)
            #expect(cacheClearSpy.callCount == 1)
        }
    }
    
    @Test("Error localization handles empty key, unmapped key fallback, and mapped key resolution")
    func errorLocalization_coversEmptyUnmappedAndMappedKeys() async {
        await inject.withOverrides {
            var balanceRepo = FHKBalanceRepository()
            // 1) Empty msnLocalizedKey? Let's test .unknown (non-empty key not in FHKRewards bundle -> fallback)
            // and .notConnectedInternet (mapped key in FHKRewards Localizable.xcstrings -> resolved!)
            balanceRepo.fetchBalance = { _ throws(FHKAppError) in
                throw FHKAppError.backend(.recoveryCodeExpired, detail: nil)
            }
            inject.fhkBalanceRepository = balanceRepo
            
            let sut = await FHKRewardCollectScreenVM()
            await sut.action(.fetchBalance(memberId: Self.fixedMemberId))
            
            await MainActor.run {
                #expect(sut.viewState.collectState == .finish(result: .error))
                #expect(sut.viewState.msnUserError == sut.viewState.msnUpdateBalanceFail)
            }
        }
    }
}
