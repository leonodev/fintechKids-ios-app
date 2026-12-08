//
//  FHKPath.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 18/11/2026.
//

import Foundation

public enum FHKPath: String, Sendable {
    case appVersion = "/api/v1/app-version/check"
    case register = "/api/v1/auth/register"
    case forgotPassword = "/api/v1/auth/forgot-password"
    case resetPassword = "/api/v1/auth/reset-password"
    case login = "/api/v1/auth/login"
    case refreshToken = "/api/v1/auth/refresh"
    case remoteConfig = "/api/v1/remote-config"
    case members = "/api/v1/family-members"
    case rewards = "/api/v1/member-rewards"
    case rewardsParent = "/api/v1/rewards"
    case goalsMember = "/api/v1/member-goals"
    case goalsParent = "/api/v1/goals"
    case task = "/api/v1/tasks"
    case balance = "/api/v1/member-balances"
    case collectRewardMember = "/api/v1/member-rewards/redeem"
}
