//
//  TextInputArea.swift
//  WhatsApp
//
//  Created by Apple on 13/10/2026.
//

import SwiftUI

struct TextInputArea: View {
    @State private var isPulsing:Bool = false
    @Binding var textMessage:String
    @Binding var isRecording:Bool
    @Binding var elapseTime:TimeInterval
    let disableSendButton:Bool
    var onActionChange:(_ action:UserActions)->Void
   
    var isSendButtonDisabled:Bool{
        return disableSendButton || isPulsing
    }
    
    var body: some View {
        HStack(alignment: .bottom) {
            imagePickerButton()
            audioRecorderButton()
            if isRecording{
                audioRecordView()
            }else{
                messageTextField()
            }
           chatSendButton()
        }.padding(5)
        .padding([.top],10)
        .background(.whatsAppWhite)
        .onChange(of:isRecording) {
            
            if isRecording{
                withAnimation(.easeInOut(duration: 1).repeatForever()) {
                    isPulsing = true
                }
            }else{
                isPulsing = false
            }
        }
       
        
        
    }
    
    private func audioRecordView()->some View{
        HStack{
           Image(systemName: "circle.fill")
                .foregroundStyle(.red)
                .scaleEffect( isPulsing ? 1.6: 1.0)
            Text("Recording Audio")
                .font(.caption)
            Spacer()
            
            Text(elapseTime.minutesAndSeconds)
                .font(.caption)
                .fontWeight(.semibold)
            
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal,10)
        .padding(.vertical,8)
        .background(.blue.opacity(0.4))
        .clipShape(Capsule())
        
    }
    
    private func messageTextField()->some View{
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
    }
}


extension TextInputArea{
    
    private func imagePickerButton()-> some View{
        Button {
            onActionChange(.showImagePicker)
        } label: {
             Image(systemName: "photo.on.rectangle.fill")
                .font(.system(size: 25))
        }.disabled(isRecording)

    }
    
    private func audioRecorderButton()-> some View{
        Button {
            onActionChange(.recordAudio)
        } label: {
            Image(systemName: isRecording ? "square.fill" : "mic.fill")
                .fontWeight(.heavy)
                .foregroundStyle(.white)
                .padding(6)
                .background( isRecording ? .red : .blue)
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
                .background(isSendButtonDisabled ? .gray.opacity(0.3) : .blue)
                .clipShape(Circle())
                .bold()
        }.disabled(isSendButtonDisabled)

    }
    
    
    
    enum UserActions{
        case sendMessage
        case showImagePicker
        case recordAudio
    }
}

#Preview {
    TextInputArea(
        textMessage: .constant(""),
        isRecording: .constant(false),
        elapseTime: .constant(0),
        disableSendButton:false)
    { action in
        
    }
}
