//
//  FHKGoalMemberDto.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 6/9/26.
//

import Foundation
import FHKDomain
import FHKCore

public struct FHKGoalMemberDto: BusinessModelProtocol {
    let goal_id: Int
    let member_id: UUID
    let name_goal: String
    let accumulated_value: Int
    let rewards_system_type: String
    let rewards_system_value: Int
    let parent_email: String
}

//extension FHKGoalMemberDto: MappeableToDomain {
//    public func toDomain() throws -> FHKGoalEntity {
//        
//        return FHKGoalEntity(id: <#T##Int#>, createdAt: <#T##String#>, goalId: <#T##Int#>, memberId: <#T##UUID#>, rewardsSystemType: <#T##String#>, rewardsSystemValue: <#T##Int#>, accumulatedValue: <#T##Int#>, parentEmail: <#T##String#>, name: <#T##String#>, parentId: <#T##Int#>, updatedAt: <#T##String#>)
//    }
//}
