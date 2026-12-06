//
//  FHKGoalListScreenVM.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 21/9/26.
//

import Foundation
import Observation
import FHKCore
import FLibInjections
import FHKDomain
import FLibUtils

@Observable
final class FHKGoalListScreenVM: FHKCore.ViewModel {
    var viewState: FHKGoalListViewState = .init()
    
    // Properties Injected
    private var fhkGoalsRepository: FHKGoalRepository {
        inject.fhkGoalsRepository
    }
    
    private var fhkConfiguration: FHKConfiguration {
        inject.fhkConfiguration
    }
    
    private var fhkAnalitycs: FHKAnalytics {
        inject.fhkAnalitycs
    }
    
    public enum Action: Equatable {
        case fetchGoals(force: Bool = false)
    }
    
    @MainActor
    public func action(_ action: Action) async {
        switch action {
            
        case .fetchGoals(let force):
            await fetchGoalList(force: force)
        }
    }
    
    func fetchGoalList(force: Bool) async {
        do {
            viewState.goalListState = .loading
            let goalsParent = try await fhkGoalsRepository.fetchParentGoals(force)
            viewState.goalParentList = goalsParent
            viewState.goalListState = !viewState.goalParentList.isEmpty
            ? .finish(result: .success)
            : .empty
        } catch let appError {
            // If the Task was cancelled when the view was closed, we exit silently.
            if appError == .cancelled { return }
            
            viewState.goalListState = .finish(result: .error)
            informateError(appError)
        }
    }
}

extension FHKGoalListScreenVM {
    
    func getParentMail() -> String? {
        guard let emailParent = fhkConfiguration.parentMail() else {
            viewState.goalListState = .finish(result: .error)
            return nil
        }
        
        return emailParent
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
