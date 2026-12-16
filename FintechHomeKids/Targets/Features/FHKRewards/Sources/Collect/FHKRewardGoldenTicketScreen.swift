//
//  FHKRewardGoldenTicketScreen.swift
//  FintechHomeKids
//
//  Created by Fredy Leon on 26/9/26.
//

import SwiftUI
import FHKCore
import FHKDesignSystem
import FHKDomain
import FLibUtils

public struct FHKRewardGoldenTicketScreen: View {
    var ticketEntity: FHKRewardChangeEntity
    
    public init(ticketEntity: FHKRewardChangeEntity) {
        self.ticketEntity = ticketEntity
    }
    
    public var body: some View {
        FHKScreenContainer(
            headerContent: {},
            content: {
                VStack {
                    Text("msn_congratulations_reward_golden_ticket".localized.capitalizingFirstLetter())
                        .font(.PangramSans.bold(FHKSize.size16))
                        .foregroundColor(FHKColor.indigo)
                        .padding()
                    
                    GoldenTicketView(recipientName: ticketEntity.memberReward.member.memberName,
                                     taskDescription: ticketEntity.memberReward.nameTask ?? "-",
                                     reward: ticketEntity.memberReward.nameReward,
                                     ticketCode: ticketEntity.ticketCode)
                }
            }
        )
        .observeLanguage()
    }
}
