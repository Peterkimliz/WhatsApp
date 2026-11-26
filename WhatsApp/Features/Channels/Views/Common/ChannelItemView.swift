//
//  ChannellIteemView.swift
//  WhatsApp
//
//  Created by Apple on 13/10/2026.
//


import SwiftUI
 struct ChannellItemView:View{
    let channel: ChannelItem
    
    var body: some View{
        HStack(alignment: .top) {
            CircularProfileImage(channel: channel, size:.small)
            VStack(alignment: .leading) {
                headerTextView()
                
                Text(channel.lastMessage)
                    .font(.callout)
                    .bold()
                    .foregroundStyle(.gray)
                    .lineLimit(2)
               
            }
        }
    }
    
    
    private func headerTextView()->some View{
        
        HStack {
            Text(channel.title)
                .bold()
                .font(.title3)
                .lineLimit(1)
            Spacer()
            
            Text(channel.lastMessageTimestamp.dateOrTimeFormat)
                .font(.callout)
                .bold()
                .foregroundStyle(.gray)
        }
        
    }
}
