//
//  FHKSplashScreenVM.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 25/8/26.
//

import Observation
import FHKCore
import FHKDomain
import FHKDesignSystem
import FLibUtils

@Observable
public final class FHKSplashScreenVM: FHKCore.ViewModel {
    var viewState: FHKSplashViewState = .init()
    
    public init() {}
    
    // Properties Injected
    private var fhkSplashRepository: FHKSplashRepository {
        inject.fhkSplashRepository
    }
    
    private var fhkLoginRepository: FHKLoginRepository {
        inject.fhkLoginRepository
    }
    
    var hasSavedAuthToken: Bool {
        inject.fhkConfiguration.hasSavedToken()
    }
    
    private var fhkConfiguration: FHKConfiguration {
        inject.fhkConfiguration
    }
    
    public enum Action: Equatable {
        case startSplash
        case readLanguageCurrent
        case tryAgain
    }
    
    @MainActor
    public func action(_ action: Action) async {
        switch action {
          
        case .startSplash:
            await startSplash()
            
        case .readLanguageCurrent:
            await readLanguageCurrent()
            
        case .tryAgain:
            await tryAgain()
        }
    }
    
    @MainActor
    private func startSplash() async {
        async let versionRequest = fetchVersionInfo()
        async let settingRequest = fetchSetting()
       
        let (versionInfo, remoteSetting) = await (versionRequest, settingRequest)
        await handleResults(version: versionInfo, setting: remoteSetting)
    }
    
    
    private func fetchVersionInfo() async -> FHKAppVersionEntity?  {
        do {
            let params = FHKAppVersionParams(platform: "IOS", currentVersion: fhkConfiguration.versionAPP())
            let infoVersion = try await fhkSplashRepository.checkVersion(params)
            return infoVersion
        } catch let appError {
            if appError == .cancelled { return nil }
            Logger.error(appError.logMessage)
            return nil
        }
    }
    
    private func fetchSetting() async -> FHKRemoteConfigEntity?  {
        do {
            let infoSetting = try await fhkSplashRepository.loadSetting()
            return infoSetting
        } catch let appError {
            if appError == .cancelled { return nil }
            Logger.error(appError.logMessage)
            return nil
        }
    }
    
    @MainActor
    private func handleResults(version: FHKAppVersionEntity?, setting: FHKRemoteConfigEntity?) async {
        if let settingData = setting {
            fhkConfiguration.saveRemoteConfig(
                settingData.enabledLanguages,
                settingData.menusBottomBarEnables,
                settingData.cachedTimeExpiration
            )
        } else {
            Logger.error("Setting Invalid")
        }
        
        guard let versionData = version else {
            viewState.splashState = .versionApp(state: .error)
            return
        }
        await validateStateVersionApp(info: versionData)
    }
    
    @MainActor
    private func validateStateVersionApp(info: FHKAppVersionEntity) async {
        let currentStateApp = VersionAppState.evaluate(
            currentVersion: info.currentVersion,
            latestVersion: info.latestVersion,
            forceUpdate: info.forceUpdate
        )
        
        if currentStateApp == .upToDate {
            await readLanguageCurrent()
        } else {
            viewState.splashState = .versionApp(state: currentStateApp)
            viewState.latestVersion = info.latestVersion
            viewState.releaseNotes = info.releaseNotes ?? "-"
            viewState.storeUrl = info.storeUrl ?? "-"
        }
    }
    
    @MainActor
    private func readLanguageCurrent() async {
        do {
            let isLanguageSelected = try await fhkSplashRepository.readLanguageCurrent()
            viewState.splashState = getStateUser(hasLanguageSelected: isLanguageSelected != nil)
        } catch let appError {
            // If the Task was cancelled when the view was closed, we exit silently.
            if appError == .cancelled { return }
            
            viewState.splashState = .loaded(nav: .goToLanguage)
            
            // If you want to react to a specific case from the backend:
            if case .backend(.recoveryCodeExpired, _) = appError {/* Here */}
        }
    }
     
    @MainActor
    private func tryAgain() async {
        viewState.splashState = .loading
        await startSplash()
    }

    private func getStateUser(hasLanguageSelected: Bool) -> FHKSplashViewState.State {
        if hasLanguageSelected && !hasSavedAuthToken {
            return .loaded(nav: .goToLogin)
        } else if hasLanguageSelected && hasSavedAuthToken {
            return .loaded(nav: .gotoHome)
        } else {
            return .loaded(nav: .goToLanguage)
        }
    }
}
