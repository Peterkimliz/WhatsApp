//
//  TextInputArea.swift
//  WhatsApp
//
//  Created by Apple on 13/10/2026.
//

import SwiftUI

struct TextInputArea: View {
    @Binding var textMessage:String
    var onActionChange:(_ action:UserActions)->Void
    
    var sendButtonDisabled:Bool{
        return textMessage.isWhiteSpaceOrEmpty
    }
    
    var body: some View {
        HStack(alignment: .bottom) {
            
            imagePickerButton()
            audioRecorderButton()
            TextField("write message.", text:$textMessage ,axis: .vertical)
                .padding(6)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(.thickMaterial)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color(.systemGray5),lineWidth: 1)
                )
            
            
            
            
            chatSendButton()
        }.padding(5)
            .padding([.top],10)
        .background(.whatsAppWhite)
        
        
    }
    
    
    
    private func imagePickerButton()-> some View{
        Button {
            onActionChange(.showImagePicker)
        } label: {
             Image(systemName: "photo.on.rectangle.fill")
                .font(.system(size: 25))
        }

    }
    
    private func audioRecorderButton()-> some View{
        Button {
        
        } label: {
        Image(systemName: "microphone.fill")
                .fontWeight(.heavy)
                .foregroundStyle(.white)
                .padding(6)
                .background(.blue)
                .clipShape(Circle())
            
        }

    }
    
    
    private func chatSendButton()-> some View{
        Button {
            onActionChange(.sendMessage)
        } label: {
            Image(systemName: "arrow.up")
                .fontWeight(.heavy)
                .foregroundStyle(.white)
                .padding(6)
                .background(sendButtonDisabled ? .gray.opacity(0.3) : .blue)
                .clipShape(Circle())
        }.disabled(sendButtonDisabled)

    }
}


extension TextInputArea{
    enum UserActions{
        case sendMessage
        case showImagePicker
    }
}

#Preview {
    TextInputArea(textMessage: .constant("")){action in 
        
    }
}
