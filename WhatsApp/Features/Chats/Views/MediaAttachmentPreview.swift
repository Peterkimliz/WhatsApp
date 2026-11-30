//
//  MediaAttachmentPreview.swift
//  WhatsApp
//
//  Created by Apple on 28/11/2026.
//

import SwiftUI

struct MediaAttachmentPreview:View{
    let mediaAttachments:[MediaAttachment]
    let onUserAction:(UserAction)->Void
    
    var body: some View{
        ScrollView(.horizontal,showsIndicators: false) {
            HStack{
              
               
                ForEach(mediaAttachments) { attachment in
                    if attachment.type == .audio(url:.stubUrl, duration: 0){
                        audioPreview(attachment: attachment)
                    }else{
                        thumbnailImagePreview(attachment: attachment)
                    }
                    
                    
                }
                
            }.padding(.horizontal,5)
        }.frame(maxWidth: .infinity)
        .frame(height: Constants.listHeight)
        .background(.whatsAppWhite)
        
    }
    
    
    
    
    private func thumbnailImagePreview(attachment:MediaAttachment)->some View{
        Image(uiImage: attachment.thumbnail)
            .resizable()
            .scaledToFill()
            .frame(width: Constants.imageWidth,height: Constants.imageHeight)
            .clipShape(RoundedRectangle(cornerRadius: 5))
            .overlay(alignment: .topTrailing) {
                cancelButton(attachment: attachment)
            }
            .overlay {
                playButton(systemName: "play.fill",attachment: attachment)
                    .opacity(attachment.type == .video(thumbNail: UIImage(), url: .stubUrl) ? 1 :0)
            }
        }
    
    private func audioPreview(attachment:MediaAttachment)->some View{
        ZStack{
            LinearGradient(colors: [.green,.green.opacity(0.3),.teal], startPoint: .topLeading, endPoint:.bottomTrailing)
            playButton(systemName: "mic.fill",attachment: attachment)
            
        }.frame(width: Constants.imageWidth * 1.5,height: Constants.imageHeight)
         .clipShape(RoundedRectangle(cornerRadius: 5))
         .overlay(alignment: .topTrailing) {
             cancelButton(attachment: attachment)
         }
    }
    
   
    
}

extension MediaAttachmentPreview{
    
    private func cancelButton(attachment:MediaAttachment)->some View{
        Button{
            onUserAction(.cancelAction(attachment: attachment))
        }label: {
            Image(systemName: "xmark")
                .imageScale(.small)
                .padding(5)
                .foregroundStyle(.white)
                .background(.white.opacity(0.3))
                .clipShape(Circle())
                .shadow(radius: 5)
                .bold()
                .padding(3)
        }
    }
    
    private func playButton(systemName:String,attachment:MediaAttachment)->some View{
        Button{
            onUserAction(.play(attachment: attachment))
        }label:{
            Image(systemName: systemName)
                .imageScale(.medium)
                .padding(10)
                .foregroundStyle(.white)
                .background(.white.opacity(0.3))
                .clipShape(Circle())
                .shadow(radius: 5)
                .bold()
        }
    }
    
    
    enum Constants{
        static let listHeight:CGFloat = 100
        static let imageHeight:CGFloat = 80
        static let imageWidth:CGFloat = 90
    }
    
    enum UserAction{
        case play(attachment:MediaAttachment)
        case cancelAction(attachment:MediaAttachment)
    }
}


#Preview {
    MediaAttachmentPreview(mediaAttachments: []) { action in
        
    }
}
