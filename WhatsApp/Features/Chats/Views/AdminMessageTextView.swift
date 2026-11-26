//
//  AdminMessageTextView.swift
//  WhatsApp
//
//  Created by Apple on 19/11/2026.
//

import SwiftUI


struct AdminMessageTextView: View{
    let channel:ChannelItem
    
    var body:some View{
        if channel.isChannelOwner{
            textView(message: "You created this channel tap to add more members")
            
        }else{
            textView(message: "\(channel.channelCreater) created this channel")
            textView(message: "\(channel.channelCreater) added you")
            
        }
        
        
    }
    
    func textView( message:String)->some View{
        
            Text(message)
            .padding(10)
            .font(.footnote)
            .background(.whatsAppWhite)
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .shadow(color:Color(.systemGray6) ,radius: 20,x: 0,y:25)
        
    }
}

#Preview {
    ScrollView{
        AdminMessageTextView(channel: .placeholder)
    }.frame(maxWidth: .infinity,maxHeight: .infinity)
        .background(Color(.systemGray6))
}
