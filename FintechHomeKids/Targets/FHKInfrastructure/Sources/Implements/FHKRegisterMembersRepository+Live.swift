//
//  FHKRegisterMembersRepository+Live.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 17/9/26.
//

import Foundation
import FHKDomain
import FHKCore
import FLibInjections

public extension FHKRegisterMemberRepository {
    
    static var live: Self {
        var repository = Self()
        
        repository.registerMembers = { memberParams throws(FHKAppError) in
            let responseDto: [FHKRegisterMemberResponseDto] = try await FHKAPI.Builder()
                .setPath(.members)
                .setMethod(.POST)
                .setBody(body: memberParams.toDto())
                .build()
                .execute()
            
            return responseDto.map { $0.toDomain() }
        }
        
        return repository
    }
}
