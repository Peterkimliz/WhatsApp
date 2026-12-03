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
    private(set) var mediaAttachments:[MediaAttachment] = []
    var showImagePicker:Bool = false
    var showImagePickerPreview:Bool{
        return !mediaAttachments.isEmpty || !photoPickerItems.isEmpty
    }
    var videoState:(show:Bool,player:AVPlayer?) = (false, nil)
    var  isRecording:Bool = false
    var elapseTime:TimeInterval = 0
    private let audioRecordingService = AudioRecordingService()
    var fileUploadManager:FilesUploadManager
    
    var disableSendButton:Bool{
        return textMessage.isWhiteSpaceOrEmpty && mediaAttachments.isEmpty
    }
    
    init(channel: ChannelItem) {
        self.channel = channel
        self.fileUploadManager = SuperbaseFileUpload.shared
        listenToAuthState()
        listenToRecordingStateChages()
        
        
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
    
  
    private func listenToRecordingStateChages(){
        audioRecordingService.$elapseTime.receive(on: DispatchQueue.main)
            .sink {[weak self] elapseTime in
                self?.elapseTime = elapseTime}.store(in: &subscriptions)
        
        audioRecordingService.$isRecording.receive(on: DispatchQueue.main)
            .sink {[weak self] isRecording in
                self?.isRecording = isRecording}.store(in: &subscriptions)
    }
    
    
    

    func handleTextInputAreaActiond( action: TextInputArea.UserActions){
        switch  action {
        case .sendMessage:
            sendMessage()
        case .showImagePicker:
            showImagePicker = true
        case .recordAudio:
          handleAudioToggle()
        }
    }
    
    private func handleAudioToggle(){
        if(audioRecordingService.isRecording){
            audioRecordingService.stopRecording {[weak self] audioUrl, audioDuration in
                self?.handleAudioAttachment(audioUrl: audioUrl, audioDuration: audioDuration)
                
            }
        }else{
            audioRecordingService.startRecording()
            
        }
        
    }
    
    
    private func handleAudioAttachment(audioUrl:URL?, audioDuration:TimeInterval){
        guard let audioUrl = audioUrl else{return}
        let audioAttachment = MediaAttachment(id: UUID().uuidString, type: .audio(url: audioUrl, duration: audioDuration))
        mediaAttachments.insert(audioAttachment, at: 0)
    }

    
    
    
    func onPhotoPickerItemChange(){
        Task{
            let audioFiles = mediaAttachments.filter({ $0.type == .audio(url: .stubUrl, duration:0)})
            mediaAttachments = audioFiles
            
            await parsePhotoItems()
            
            
        }
    }
    
    private func parsePhotoItems()async{
        for photoItem in photoPickerItems{
            
            if photoItem.isVideo{
                
                guard let movieData = try? await photoItem.loadTransferable(type: VideoPickerTransferable.self),
                    let thumbnail = try? await movieData.url.generateVideoThumbnail(),
                      let itemIdentifier = photoItem.itemIdentifier
                else {return}
                
                let videoAttachment = MediaAttachment(id:itemIdentifier, type: .video(thumbNail: thumbnail, url: movieData.url) )
                       
                mediaAttachments.insert(videoAttachment, at: 0)
            }else{
                guard let imageData = try? await photoItem.loadTransferable(type: Data.self),
                      let uiImage = UIImage(data: imageData),
                     let itemIdentifier = photoItem.itemIdentifier
                        else{ return }
                let photoAttachment = MediaAttachment(id: itemIdentifier, type: .photo(thumbNail: uiImage))
                mediaAttachments.insert(photoAttachment, at: 0)
            }
            
            
        }
        
        
    }

    
    func handleMediaAttachmentActions(action:MediaAttachmentPreview.UserAction){
        switch action {
        case .play(let attachment):
            handleMediaPlayerPlay(mediaUrl: attachment.mediaUrl)
        case .cancelAction(let attachment):
            handleMediaRemoval(attachment:attachment)
        }
    }
    
    private func handleMediaPlayerPlay(mediaUrl:URL?){
        guard let url = mediaUrl else{ return}
        videoState.player = AVPlayer(url: url)
        videoState.show = true
    
    }
    
    private func handleMediaRemoval(attachment:MediaAttachment){
        guard let index = mediaAttachments.firstIndex(where: {$0.id == attachment.id}) else{return}
        mediaAttachments.remove(at: index)
        
        guard let index = photoPickerItems.firstIndex(where: {$0.itemIdentifier == attachment.id}) else{return}
        photoPickerItems.remove(at: index)
        
        
    }
    
    
    
    func hideMediaPlayerHide(){
//        videoState.player?.currentItem.
        videoState.player = nil
        videoState.show = false
    }
    
    
    private func sendMessage(){
        guard let currentUser = currentUser else {return}
        if mediaAttachments.isEmpty{
            MessageService.shared.sendMessage(channel: channel, user: currentUser, textMessage: textMessage) {
                textMessage = ""
            }
        }else{
            sendMultiMediaMessage(text: textMessage, attachments: mediaAttachments)
        }
        
    }
    
    private func sendMultiMediaMessage(text:String,attachments: [MediaAttachment]){
        attachments.forEach {attachment in
            switch attachment.type {
            case .photo:
                handlePhotoUpload(attachment,text)
            case .video:
                break
            case .audio:
                break
            }
        }
        
    }
    
    private func handlePhotoUpload(_ attachment:MediaAttachment,_ text:String){
        Task{
            let result = try? await fileUploadManager.uploadImage(for:.photoMessage, image: attachment.thumbnail)
            guard let result = result ,let currentUser = currentUser else{return}
            let message = MessageUploadParams(
                channel: channel,
                text: text,
                type: .photo,
                thumbNail: result.absoluteString,
                videoUrl: nil,
                audioDuration: nil,
                audioUrl: nil,
                attachement: attachment,
                sender: currentUser)
            
            MessageService.shared.sendMediaMessage(messageUploadParams: message) {
                mediaAttachments.removeAll(where: {$0.id == attachment.id})
                photoPickerItems.removeAll(where: {$0.itemIdentifier == attachment.id})
            }
            
           print(result)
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
    
    
    
}
