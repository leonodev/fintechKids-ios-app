//
//  FHKRegisterMembersScreenVM.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 17/9/26.
//

import Foundation
import Observation
import FHKCore
import FLibInjections
import FHKDomain
import FLibUtils

@Observable
final class FHKRegisterMembersScreenVM: FHKCore.ViewModel {
    var viewState: FHKRegisterMembersViewState = .init()
    
    private var fhkRepository: FHKRegisterMemberRepository {
        inject.fhkRegisterMembersRepository
    }
    
    public var fhkModal: FHKModal {
        inject.fhkModal
    }
    
    private var fhkAnalitycs: FHKAnalytics {
        inject.fhkAnalitycs
    }
    
    // Other Properties
    public var familyMembers: [FHKRegisterMemberParams] = []
    public var isEnableBtnRegisterMember: Bool {
        !familyMembers.isEmpty
    }
    
    public enum Action: Equatable {
        case newMember
        case clearInfomember(avatarName: String)
        case registerMembers
        case removeMember(member: FHKRegisterMemberParams)
    }
    
    func action(_ action: Action) async {
        switch action {
            
        case .newMember:
            await newMember()

        case .clearInfomember(let avatar):
            await clearInfoMember(avatarName: avatar)
            
        case .registerMembers:
            await registerMembers()
            
        case .removeMember(let member):
            await removeMember(member)
        }
    }
    
    @MainActor
    func newMember() async {
        if !viewState.parentEmail.isEmpty, !viewState.nameFamily.isEmpty {
            preparateNewMember(emailParent: viewState.parentEmail,
                               familyName: viewState.nameFamily)
        } else {
            viewState.registerMembersState = .finish(result: .error)
            informateError(FHKMembersError.getInfoFamilyFailed)
        }
    }
    
    
    func preparateNewMember(emailParent: String, familyName: String) {
        let newMember = FHKRegisterMemberParams(emailParent: emailParent,
                                                identificationUUID: UUID(),
                                                memberName: viewState.memberNewName,
                                                avatarName: viewState.selectedAvatarName,
                                                nameFamily: familyName)
        familyMembers.append(newMember)
    }
    
    @MainActor
    func clearInfoMember(avatarName: String) async {
        clearInfoNewMember(avatarName: avatarName)
    }
    
    @MainActor
    func registerMembers() async {
        viewState.registerMembersState = .loading
        
        do {
            let members = try await fhkRepository.registerMembers(familyMembers)
            viewState.registerMembersState = .finish(result: .success)
//        } catch let error as FHKSupabaseError {
//            viewState.registerMembersState = .finish(result: .error)
//            informateError(error)
        } catch {
            informateError(FHKMembersError.addMembersFailed)
            viewState.registerMembersState = .finish(result: .error)
        }
    }
    
    @MainActor
    func removeMember(_ member: FHKRegisterMemberParams) async {
        familyMembers.removeAll(where: { $0.identificationUUID == member.identificationUUID })
    }
    
//    func getNameMember(member: FHKRegistersMemberEntity) -> String {
//        member.memberName
//    }
//    
//    func getAvatarMember(member: FHKRegistersMemberEntity) -> String {
//        member.avatarName
//    }
    
    func getIconName(member: FHKRegistersMemberEntity) -> String {
        member.iconName
    }
    
    func clearInfoNewMember(avatarName: String) {
        viewState.selectedAvatarName = avatarName
        viewState.memberNewName = ""
    }
}

private extension FHKRegisterMembersScreenVM {
    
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
