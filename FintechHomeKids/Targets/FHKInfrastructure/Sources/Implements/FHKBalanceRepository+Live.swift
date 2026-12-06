//
//  FHKBalanceRepository+Live.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 15/9/26.
//

import Foundation
import Supabase
import FHKDomain
import FLibUtils
import PostgREST
import FHKCore

public extension FHKBalanceRepository {
    
    static var live: Self {
        var repository = Self()
        let emailParent = inject.fhkConfiguration.parentMail() ?? ""
        
        repository.fetchBalance = { memberId throws(FHKAppError) in
            let responseDto: FHKBalanceResponseDto = try await FHKAPI.Builder()
                .setPath(.balance)
                .setUrlParams(["member_id": memberId.uuidString,
                               "email_parent": emailParent
                ])
                .setMethod(.GET)
                .build()
                .execute()
            
            return responseDto.toDomain()
        }
        
        repository.updateBalance = { memberId, params throws(FHKAppError) in
            let responseDto: FHKBalanceResponseDto = try await FHKAPI.Builder()
                .setPath(.balance, pathParam: memberId.uuidString)
                .setBody(body: params.toDto())
                .setMethod(.PATCH)
                .build()
                .execute()
            
               
            return responseDto.toDomain()
        }
        
        repository.sendGoldenTicket = { data throws(FHKAppError) in
            //try await balance.sendGoldenTicket(data: data)
        }
        
        return repository
    }
}
