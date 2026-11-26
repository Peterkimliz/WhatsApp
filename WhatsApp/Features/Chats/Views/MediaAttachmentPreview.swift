//
//  MediaAttachmentPreview.swift
//  WhatsApp
//
//  Created by Apple on 25/11/2026.
//

import SwiftUI

struct MediaAttachmentPreview:View{
    let mediaAttachments:[MediaAttachment]
    let mediaPlayerActions:(UserActions)->Void
    var body:some View{
        ScrollView(.horizontal,showsIndicators: false) {
            HStack {
                ForEach(mediaAttachments) { attachment in
                    thumbnailImagePreview(attachment)
                }
            }
        }.frame(maxWidth: .infinity)
        .frame(height: Constants.listHeigt)
        .background(.whatsAppWhite)
        
    }
}


extension  MediaAttachmentPreview{
    
    enum UserActions{
        case playMedia(attachment:MediaAttachment)
        case removeMedia(attachment:MediaAttachment)
    }
    
    
    private func audioPreview(attachment:MediaAttachment)->some View{
        ZStack{
            LinearGradient(colors: [.green,.green.opacity(0.4),.teal], startPoint: .topLeading, endPoint: .bottomTrailing)
            playButton(systemName: "mic.fill",attachment: attachment)
            
        }
        .frame(width: Constants.imageWidth*1.5,height: Constants.imageHeight)
        .clipShape(RoundedRectangle(cornerRadius: 5))
        .overlay(alignment: .topTrailing) {
            cancelButton(attachment)
        }
    }
    private func thumbnailImagePreview(_ attachment:MediaAttachment)->some View{
        Image(uiImage: attachment.thumbnail)
            .resizable()
            .scaledToFill()
            .frame(width: Constants.imageWidth,height: Constants.imageHeight)
            .clipShape(RoundedRectangle(cornerRadius: 5))
            .overlay(alignment: .topTrailing) {
                cancelButton(attachment)
            }
            .overlay {
                playButton(systemName: "play.fill",attachment: attachment)
                    .opacity(attachment.type == .video(thumbnail: UIImage(), URL: .stubUrl) ? 1 : 0)
            }
    }
    
    private func cancelButton(_ attachment:MediaAttachment)->some View{
        Button{
            mediaPlayerActions(.removeMedia(attachment: attachment))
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
                .padding(2)
        }
    }
    
    private func playButton(systemName:String,attachment:MediaAttachment)->some View{
        Button{
            
            mediaPlayerActions(.playMedia(attachment: attachment))
            
        }label:{
            Image(systemName: systemName)
                .scaledToFit()
                .imageScale(.medium)
                .foregroundStyle(.white)
                .padding(10)
                .background(.white.opacity(0.5))
                .clipShape(Circle())
                .shadow(radius: 5)
                .bold()
        }
            
    }
    
    
    
    
    
    private enum Constants{
        static let listHeigt:CGFloat = 100
        static let imageWidth:CGFloat = 90
        static let imageHeight:CGFloat = 80
    }
}


#Preview {
    MediaAttachmentPreview(mediaAttachments: []) { action in
        
    }
}
