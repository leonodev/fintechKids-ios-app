//
//  FHKMemberDetailScreenVM.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 15/9/26.
//

import Foundation
import Observation
import FHKCore
import FLibInjections
import FHKDomain
import FLibUtils

@Observable
final class FHKMemberDetailScreenVM: FHKCore.ViewModel {
    
    var viewState: FHKMemberDetailState = .init()
    
    // Properties injected
    private var fhkBalanceRepository: FHKBalanceRepository {
        inject.fhkBalanceRepository
    }
    
    private var fhkHomeRepository: FHKHomeRepository {
        inject.fhkHomeRepository
    }
    
    private var fhkAnalitycs: FHKAnalytics {
        inject.fhkAnalitycs
    }
    
    public enum Action: Equatable {
        case fetchMemberBy(memberId: UUID)
        case getBalanceMember(memberId: UUID)
    }
    
    @MainActor
    public func action(_ action: Action) async {
        switch action {
            
        case .fetchMemberBy(let memberId):
            await fetchMemberInformation(memberId: memberId)
            
        case .getBalanceMember(let memberId):
            await getBalanceMember(memberId)
        }
    }
}

private extension FHKMemberDetailScreenVM {
    func fetchMemberInformation(memberId: UUID) async {
        
        async let member = getInfoMember(memberId)
        async let balance = getBalanceMember(memberId)
        
        let (fetchedMember, fetchedBalance) = await (member, balance)
        viewState.member = fetchedMember
        viewState.balance = fetchedBalance
        viewState.memberState = .loaded
    }
    
    func getInfoMember(_ memberId: UUID) async -> FHKRegistersMemberEntity? {
        do {
            let infoMember = try await fhkHomeRepository.fetchMemberById(memberId)
            return infoMember
        } catch let appError {
            // If the Task was cancelled when the view was closed, we exit silently.
            if appError == .cancelled { return nil }
            
            viewState.memberState = .finish(result: .error)
            informateError(appError)
            
            // If you want to react to a specific case from the backend:
            if case .backend(.recoveryCodeExpired, _) = appError {/* Here */}
            
            return nil
        }
    }
    
    @discardableResult
    func getBalanceMember(_ memberId: UUID) async -> FHKBalanceEntity? {
        do {
            let balanceMember = try await fhkBalanceRepository.fetchBalance(memberId)
            return balanceMember
        } catch let appError {
            // If the Task was cancelled when the view was closed, we exit silently.
            if appError == .cancelled { return nil }
            
            viewState.memberState = .finish(result: .error)
            informateError(appError)
            
            // If you want to react to a specific case from the backend:
            if case .backend(.recoveryCodeExpired, _) = appError {/* Here */}
            
            return nil
        }
    }
    
    func informateError(_ error: some FHKError) {
        // We only send to Firebase if the error is configured to be reported.
        if error.isShouldTrack {
            fhkAnalitycs.track(.error(.init(from: error)))
        }
        
        // We show the user the localized message (UX)
        viewState.msnUserError = error.msnLocalizedKey.localized
        
        // We print the full details to the console (Debug)
        Logger.error(error.logMessage)
    }
}
