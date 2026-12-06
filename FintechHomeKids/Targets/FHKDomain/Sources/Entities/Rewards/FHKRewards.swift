////
////  FHKRewards.swift
////  FintechHomeKids
////
////  Created by Fredy Leon on 24/9/26.
////
//
//import FLibInjections
//
//public struct FHKRewards: Sendable {
//    public var createReward:
//    @Sendable(FHKRewardParentEntity) async throws -> Void = { _ in }
//    
//    public var fetchRewards:
//    @Sendable(String) async throws -> [FHKRewardParentEntity] = { _ in [] }
//    
//    public var fetchRewardCollected:
//    @Sendable(String) async throws -> [FHKRewardCollectedEntity] = { _ in [] }
//    
//    public init() {}
//}
//
//// MARK: - KeyPath Access
//public extension DependenciesInjection {
//    
//    var fhkRewards: FHKRewards {
//        get { get(FHKRewards.self, preview: .preview, testing: .test) }
//        set { set(newValue, for: FHKRewards.self) }
//    }
//}
//
//// MARK: - Mocks & Previews
//#if DEBUG
//extension FHKRewards {
//    static var test: Self {
//        Self()
//    }
//    
//    static var preview: Self {
//        var preview = Self()
//        
//        preview.createReward = { _ in }
//        
//        preview.fetchRewards = { _ in
//            FHKRewardParentEntity.previewItem(2)
//        }
//        
//        preview.fetchRewardCollected = { _ in
//            FHKRewardCollectedEntity.previewItem(2)
//        }
//        
//        return preview
//    }
//}
//#endif
