//
//  MediaPlayer.swift
//  WhatsApp
//
//  Created by Apple on 26/11/2026.
//

import SwiftUI
import AVKit

struct MediaPlayerView:View{
    let player:AVPlayer
    let onMediaPlayerClose:()->Void
    
    var body: some View{
        VideoPlayer(player: player)
            .frame(maxWidth: .infinity,maxHeight: .infinity)
            .ignoresSafeArea()
            .overlay(alignment: .topLeading, content: {
                cancelButton()
            })
            .onAppear {
                player.play()
            }
        
    }
    
   
}

extension MediaPlayerView{
    
    private func cancelButton()->some View{
        Button{
            onMediaPlayerClose()
        }label: {
            Image(systemName: "xmark")
                .scaledToFit()
                .imageScale(.small)
                .foregroundStyle(.white)
                .padding(5)
                .background(.white.opacity(0.5))
                .clipShape(Circle())
                .shadow(radius: 5)
                .bold()
                .padding(5)
        }
    }
}
