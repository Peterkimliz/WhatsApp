//
//  AdminMessageTextView.swift
//  WhatsApp
//
//  Created by Apple on 19/11/2026.
//

import SwiftUI


struct ChannelCreationTextView:View{
    @Environment(\.colorScheme) private var colorScheme
    
    var background:Color{
        return colorScheme == .dark ? .black : Color.yellow
    }
    
    var body:some View{
         
        ZStack(alignment: .top){
            Text("\(Image(systemName: "lock.fill")) Messages and calls are end-to-end encrypted. Only people in the chat can read, listen to, or share them.  \(Text("Learn More").bold())")

               }.font(.footnote)
               .padding(10)
               .frame(maxWidth: .infinity)
               .background(background)
               .clipShape(RoundedRectangle(cornerRadius: 8))
               .padding(.horizontal,30)
               .padding(.vertical,3)
              
        
    }
    
}

#Preview {
    ChannelCreationTextView()
}

