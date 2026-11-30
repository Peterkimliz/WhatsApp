//
//  MediaPlayer.swift
//  WhatsApp
//
//  Created by Apple on 28/11/2026.
//

import SwiftUI
import AVKit

struct MediaPlayerView:View{
    let player:AVPlayer
    let onCancelButtonClicked:()->Void
    
    var body: some View{
        VideoPlayer(player: player)
            .frame(maxWidth: .infinity,maxHeight: .infinity)
            .onAppear {
                player.play()
            }.overlay(alignment: .topLeading) {
                cancelButton()
            }
        
    }
    
    private func cancelButton()->some View{
        Button{
            onCancelButtonClicked()
        }
        label:{
            Image(systemName: "xmark")
                .imageScale(.medium)
                .padding(10)
                .foregroundStyle(.white)
                .background(.white.opacity(0.3))
                .clipShape(Circle())
                .shadow(radius: 5)
                .bold()
                .padding(3)
        }
    }
    
}
