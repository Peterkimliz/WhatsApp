//
//  ChatRoomScreen.swift
//  WhatsApp
//
//  Created by Apple on 13/10/2026.
//

import SwiftUI
import PhotosUI
struct ChatRoomScreen: View {
    let channel:ChannelItem
    @State private var viewModel:ChatroomViewModel
    
    init(channel: ChannelItem) {
        self.channel = channel
        _viewModel = State(wrappedValue: ChatroomViewModel(channel: channel))
    }
    
    
    var body: some View {
        ZStack{
            Image(.chatbackground)
                .resizable()
            
            ScrollView(showsIndicators: false){
                ForEach(viewModel.messages) { item   in
                    
                    switch item.type{
                    case .text:
                        BubbleTextView(messageItem: item)
                    case .photo, .video:
                        BubbleImageView(messageItem: item)
                    case .audio:
                        BubbleAudioView(messageItem: item)
                        
                    case .adminType(let adminMessageType):
                        switch adminMessageType{
                        case .channelCreated:
                            ChannelCreationTextView()
                            if(!channel.isDirectChannel){
                                AdminMessageTextView(channel: channel)
                            }
                            
                        default:
                            Text("")
                            
                        }
                    }
                }
                
                
            }
            
        }
        .photosPicker(
            isPresented: $viewModel.showPhotoPicker,
            selection:$viewModel.photoPickerItems,
            photoLibrary: .shared())
        .onChange(of: viewModel.photoPickerItems, {
            viewModel.onPhotoPickerItemSelection()
        })
        .fullScreenCover(isPresented: $viewModel.videoState.show){
            
            if let player = viewModel.videoState.player{
                MediaPlayerView(player: player) {
                    viewModel.handleMediaPlayerCancelAction()
                }
            }
            
        }
        .safeAreaInset(edge: .bottom,content: {bottomSafeArearView()})
        .animation(.easeInOut, value: viewModel.showPhotoPickerPreview)
        .toolbar(.hidden, for:.tabBar)
        .toolbar {
            toolBarLeading()
            toolBarTrailing()
        }
    }
    private func bottomSafeArearView()->some View{
        VStack{
            if viewModel.showPhotoPickerPreview{
                MediaAttachmentPreview(mediaAttachments: viewModel.mediaAttachments) { action in
                    viewModel.handleMediaActions(action: action)
                }
            }
            TextInputArea(textMessage:$viewModel.textMessage){action in
                viewModel.handleTextInputAreaActiond(action: action)
            }
        }
    }
}



private extension ChatRoomScreen{
    
    @ToolbarContentBuilder
    private func toolBarLeading()->some ToolbarContent{
        ToolbarItem(placement: .topBarLeading) {
            HStack{
                CircularProfileImage(channel: channel, size:.small )
                
                Text(channel.title)
                    .font(.headline)
                    .bold()
                    .fixedSize(horizontal: true, vertical: false)
                
            }
        }.sharedBackgroundVisibility(.hidden)
    }
    @ToolbarContentBuilder
    
    private func toolBarTrailing()->some ToolbarContent{
        ToolbarItemGroup(placement: .topBarTrailing, ) {
            Button {
                
            } label: {
                Image(systemName: "video")
            }
            
            Button {
                
            } label: {
                Image(systemName: "phone")
            }

        }.sharedBackgroundVisibility(.hidden)
    }
    
    
    
}

#Preview {
    NavigationStack{
        ChatRoomScreen(channel: .placeholder)
    }
}
