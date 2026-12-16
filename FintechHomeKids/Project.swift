import ProjectDescription
import ProjectDescriptionHelpers

// MARK: - App Principal
let appTarget = Target.app(
    name: "FintechHomeKids",
    dependencies: [
        .target(name: "FHKAuth"),
        .target(name: "FHKHome"),
        .target(name: "FHKMembers"),
        .target(name: "FHKGoals"),
        .target(name: "FHKRewards"),
        .target(name: "FHKTasks"),
        .target(name: "FHKInfrastructure"),
        .target(name: "FHKCore")
    ]
)

// MARK: - Core, Design System & Testing
let coreTarget = Target.module(
    name: "FHKCore",
    path: "Targets/FHKCore",
    hasTests: true,
    dependencies: [
        .external(name: "FLibInjections"),
        .external(name: "FLibUtils"),
        .external(name: "FLibStorage")
    ]
)

let designSystemTarget = Target.module(
    name: "FHKDesignSystem",
    path: "Targets/FHKCore",
    hasTests: false,
    hasExample: true,
    dependencies: [
        .target(name: "FHKCore"),
        .external(name: "Lottie"),
        .external(name: "Algorithms")
    ]
)

// MARK: - Domain
let domainTarget = Target.module(
    name: "FHKDomain",
    hasTests: false,
    dependencies: [
        .target(name: "FHKCore")
    ]
)

// MARK: - Infrastructure
let infrastructureTarget = Target.module(
    name: "FHKInfrastructure",
    hasTests: false,
    dependencies: [
        .target(name: "FHKDomain"),
        .target(name: "FHKCore"),
        .external(name: "Supabase"),
        .external(name: "FirebaseAnalytics"),
        .external(name: "FirebaseFirestore"),
        .external(name: "FirebaseCrashlytics"),
        .external(name: "FirebaseMessaging"),
        .external(name: "FirebaseRemoteConfig")
    ]
)

// MARK: - Features
let authFeatureTarget = Target.module(
    name: "FHKAuth",
    path: "Targets/Features",
    hasTests: true,
    hasExample: true,
    dependencies: [
        .target(name: "FHKDomain"),
        .target(name: "FHKDesignSystem"),
        .target(name: "FHKCore")
    ],
    testPlanPath: "Targets/Features/FHKAuth/FHKAuth.xctestplan"
)

let homeFeatureTarget = Target.module(
    name: "FHKHome",
    path: "Targets/Features",
    hasTests: true,
    hasExample: true,
    dependencies: [
        .target(name: "FHKDomain"),
        .target(name: "FHKDesignSystem"),
        .target(name: "FHKCore")
    ]
)

let membersFeatureTarget = Target.module(
    name: "FHKMembers",
    path: "Targets/Features",
    hasTests: true,
    hasExample: true,
    dependencies: [
        .target(name: "FHKDomain"),
        .target(name: "FHKDesignSystem"),
        .target(name: "FHKCore")
    ]
)

let goalsFeatureTarget = Target.module(
    name: "FHKGoals",
    path: "Targets/Features",
    hasTests: true,
    hasExample: true,
    dependencies: [
        .target(name: "FHKDomain"),
        .target(name: "FHKDesignSystem"),
        .target(name: "FHKCore")
    ]
)

let rewardsFeatureTarget = Target.module(
    name: "FHKRewards",
    path: "Targets/Features",
    hasTests: true,
    hasExample: true,
    dependencies: [
        .target(name: "FHKDomain"),
        .target(name: "FHKDesignSystem"),
        .target(name: "FHKCore")
    ],
    testPlanPath: "Targets/Features/FHKRewards/FHKRewards.xctestplan"
)

let tasksFeatureTarget = Target.module(
    name: "FHKTasks",
    path: "Targets/Features",
    hasTests: true,
    hasExample: true,
    dependencies: [
        .target(name: "FHKDomain"),
        .target(name: "FHKDesignSystem"),
        .target(name: "FHKCore")
    ]
)


// MARK: - Project Assembly
let project = Project.makeApp(
    name: "FintechHomeKids",
    targets: [
        [appTarget],
        coreTarget,
        designSystemTarget,
        domainTarget,
        infrastructureTarget,
        
        //Features
        authFeatureTarget,
        homeFeatureTarget,
        membersFeatureTarget,
        goalsFeatureTarget,
        rewardsFeatureTarget,
        tasksFeatureTarget
    ],
    schemes:
        Scheme.makeSchemes(appName: "FintechHomeKids") + [
        Scheme.makeSchemeTestplan(for: "FHKAuth", testPlanName: "FHKAuth"),
        Scheme.makeSchemeTestplan(for: "FHKRewards", testPlanName: "FHKRewards"),
        Scheme.makeSchemeExample(for: "FHKDesignSystemExample"),
        Scheme.makeSchemeExample(for: "FHKAuthExample"),
        Scheme.makeSchemeExample(for: "FHKHomeExample"),
        Scheme.makeSchemeExample(for: "FHKMembersExample"),
        Scheme.makeSchemeExample(for: "FHKGoalsExample"),
        Scheme.makeSchemeExample(for: "FHKRewardsExample"),
        Scheme.makeSchemeExample(for: "FHKTasksExample")
    ],
    additionalFiles: [
        .glob(pattern: .relativeToRoot("README.md")),
        .glob(pattern: .relativeToRoot("AGENTS.md")),
        .glob(pattern: .relativeToRoot("IA/**/*.md")),
        .glob(pattern: .relativeToRoot("IA/assets/*.svg")),
        .glob(pattern: .relativeToRoot(".agents/skills/**/*.md"))
    ]
)
