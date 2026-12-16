//
//  FHKRewardPrepareChangeParams.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 07/12/2026.
//

import Foundation

public struct FHKRewardPrepareChangeParams: Sendable, Equatable, Hashable {
    public let memberId: UUID
    public let parentEmail: String
    public let task: FHKCreateTaskEntity
    public let workType: FHKWorkType
    public let destinationType: FHKRewardDestinationType
    
    public init(memberId: UUID,
                parentEmail: String,
                task: FHKCreateTaskEntity,
                workType: FHKWorkType,
                destinationType: FHKRewardDestinationType
    ) {
        self.memberId = memberId
        self.parentEmail = parentEmail
        self.task = task
        self.workType = workType
        self.destinationType = destinationType
    }
}
