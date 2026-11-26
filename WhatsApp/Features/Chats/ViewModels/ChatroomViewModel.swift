//  ChannelRoomViewModel.swift
//  WhatsApp
//  Created by Apple on 18/11/2026.

import Foundation
import Combine
import PhotosUI
import SwiftUI

@Observable
final class ChatroomViewModel{
    private var channel:ChannelItem
    var textMessage:String = ""
    var currentUser:UserItem?
    var subscriptions = Set<AnyCancellable>()
    private(set) var messages = [MessageItem]()
    private var messagesDict:[String:MessageItem] = [ : ]
    
    var photoPickerItems:[PhotosPickerItem] = []
    var mediaAttachments = [MediaAttachment]()
    var showPhotoPicker = false
    var showPhotoPickerPreview:Bool{
       return  !mediaAttachments.isEmpty
    }
   var videoState:(show:Bool,player:AVPlayer?) = (false,nil)
    
    

    

    init(channel: ChannelItem) {
        self.channel = channel
        listenToAuthState()
    }
    
    deinit {
        subscriptions.forEach { sub in sub.cancel()}
        subscriptions.removeAll()
        currentUser = nil
    }
    
   private func listenToAuthState(){
        AuthService.shared.authState.receive(on: DispatchQueue.main).sink {[weak self]authState in
            guard let self = self else{ return}
            switch authState{
            case .loggedIn(let user):
                self.currentUser = user
                if self.channel.hasFetchedAllChannelMembers{
                    self.fetchMessages()
                }else{
                    self.fetchChannelMembers()
                }
                
            default:
                break
            }
            
        }.store(in: &subscriptions)
        
        
    }
    

    
    
    func handleTextInputAreaActiond( action: TextInputArea.UserActions){
        switch  action {
        case .sendMessage:
            sendMessage()
        case .showImagePicker:
            showPhotoPicker = true
            
        }
    }
    
    func sendMessage(){
        guard let currentUser = currentUser else {return}
        MessageService.shared.sendMessage(channel: channel, user: currentUser, textMessage: textMessage) {
            textMessage = ""
        }
        
    }
    
   private  func fetchMessages(){
       print("The channel has these members \(channel.members.compactMap{$0.username})")
        
        MessageService.shared.fetchMessages(channel: channel) { [weak self] messages in
            print("Messages are \(messages)")
            
            messages.forEach {message in
                self?.messagesDict[message.id] = message
                self?.reload()
            }
            
        }
        
    }
    
    
    
   private func reload(){
        messages = Array(messagesDict.values)
        messages.sort {$0.timeStamp < $1.timeStamp}
    }
    
    private func fetchChannelMembers(){
       
        guard let currentUser = currentUser else{ return}
        let alreadyFetchedUsers = channel.members.compactMap{$0.id}
        var membersToFetch = channel.memberUids.filter{ !alreadyFetchedUsers.contains($0) }
        membersToFetch = membersToFetch.filter{$0 != currentUser.id}
        UserService.shared.fetchUsers(usersIds:membersToFetch) {[weak self] userNode in
            self?.channel.members.append(contentsOf: userNode.users)
            self?.fetchMessages()
         }
    }
    
    
    func onPhotoPickerItemSelection(){
        Task{
            mediaAttachments.removeAll()
           await parsePhotoItemsSelected(photoItems: photoPickerItems)
        }
    }
    
    private func parsePhotoItemsSelected(photoItems:[PhotosPickerItem])async{
        for photoItem in photoItems{
            if photoItem.isVideo{
                if let videoData = try? await photoItem.loadTransferable(type: VideoPickerTransformer.self),let thumbnail = try? await videoData.url.generateVideoThumbnail(),
                   let itemIdentifier = photoItem.itemIdentifier{
                    let attachment = MediaAttachment(id:itemIdentifier, type: .video(thumbnail: thumbnail, URL: videoData.url))
                    mediaAttachments.insert(attachment, at:0)
                }
                
            }
            else{
                guard let imageData = try? await photoItem.loadTransferable(type: Data.self),
                      let uiImage = UIImage(data: imageData),
                      let itemIdentifier = photoItem.itemIdentifier else{ return}
                let attachment = MediaAttachment(id:itemIdentifier, type: .photo(thumbnail: uiImage))
                mediaAttachments.insert(attachment, at: 0)
            }
            
        }
        
    }
    
    func handleMediaActions(action:MediaAttachmentPreview.UserActions){
        switch action{
        case .playMedia(let attachment):
            guard let url = attachment.attahmentUrl else { return}
            videoState.show = true
            videoState.player = AVPlayer(url: url)
        case .removeMedia(let attachment):
            handleRemovalOfPickerMediaItem(attachment: attachment)
        }
    }
    private func handleRemovalOfPickerMediaItem(attachment:MediaAttachment){
        guard let index = mediaAttachments.firstIndex(where:{$0.id == attachment.id}) else{ return}
        mediaAttachments.remove(at: index)
        guard let index = photoPickerItems.firstIndex(where:{$0.itemIdentifier == attachment.id}) else{ return}
        photoPickerItems.remove(at: index)
    }
    
    func handleMediaPlayerCancelAction(){
//        videoState.player?.currentItem{nil}
        videoState.player = nil
        videoState.show = false
    }
    
}
