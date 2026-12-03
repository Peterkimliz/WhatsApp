//
//  ChatService.swift
//  WhatsApp
//
//  Created by Apple on 18/11/2026.
//

import Foundation
import Firebase
import SwiftUI


protocol MessageProvider{
    static var shared:MessageProvider{ get }
    
    func sendMessage(channel:ChannelItem,user:UserItem,textMessage:String, completionHandler:()->Void)
    func sendMediaMessage(messageUploadParams:MessageUploadParams, completionHandler:()->Void)

    func fetchMessages(channel:ChannelItem,completionHandler:@escaping([MessageItem])->Void)
    
}


final class MessageService : MessageProvider{
   
    
    static let shared: MessageProvider = MessageService()
    private init(){
        
    }
    
    
    
    func fetchMessages(channel: ChannelItem, completionHandler: @escaping ([MessageItem]) -> Void) {
        
        FirebaseConstants.ChannelMessages.child(channel.id).observe(.value) { snapshot in
            let dict:[String:Any] = snapshot.value as? [String:Any] ?? [:]
            var messages = [MessageItem]()
            dict.forEach { key,value in
                let messageDict = value as?[String:Any] ?? [:]
                let messageItem = MessageItem(id: key,isGroupChat: !channel.isDirectChannel, dict: messageDict)
                messages.append(messageItem)
                if messages.count == snapshot.childrenCount{
                    completionHandler(messages)
                }
            }
            
        } withCancel: {error in
            print("Error fetching chats \(error.localizedDescription)")
        }

        
    }
    
    func sendMessage(channel: ChannelItem, user: UserItem, textMessage: String, completionHandler: () -> Void) {
        
        guard let messageId = FirebaseConstants.ChannelMessages.childByAutoId().key else{return}
        let timestamp = Date().timeIntervalSince1970
        
        let channelDict:[String:Any] = [
            .channelLastMessage:textMessage,
            .channelLastMessageTimestamp:timestamp
        ]
        
        let messageDict:[String:Any] = [
            .message:textMessage,
            .messageOwner:user.id,
            .messageTimestamp:timestamp,
            .messageType: MessageType.text.title
            
        ]
        
        FirebaseConstants.ChannelRef.child(channel.id).updateChildValues(channelDict)
        FirebaseConstants.ChannelMessages.child(channel.id).child(messageId).setValue(messageDict)
        completionHandler()

        
    }
    
    func sendMediaMessage(messageUploadParams: MessageUploadParams, completionHandler: () -> Void) {
        guard let messageId = FirebaseConstants.ChannelMessages.childByAutoId().key else{ return }
        let timestamp = Date().timeIntervalSince1970
        
        let channelDict:[String:Any] = [
            .channelLastMessage:messageUploadParams.text,
            .channelLastMessageTimestamp:timestamp,
            .channelLastMessageType: messageUploadParams.type.title
        ]
        
        var messageDict:[String:Any] = [
            .message:messageUploadParams.text,
            .messageOwner:messageUploadParams.ownerUid,
            .messageTimestamp:timestamp,
            .messageType: messageUploadParams.type.title
            
        ]
        messageDict[.messageThumbnail] = messageUploadParams.thumbNail ?? nil
        messageDict[.messageThumbnailHeight] = messageUploadParams.thumbnailHeight ?? nil
        messageDict[.messageThumbnailWidth] = messageUploadParams.thumbnailWidth ?? nil
        
        FirebaseConstants.ChannelRef.child(messageUploadParams.channel.id).updateChildValues(channelDict)
        FirebaseConstants.ChannelMessages.child(messageUploadParams.channel.id).child(messageId).setValue(messageDict)
        completionHandler()
        
        
        
    }
    
    
}

struct MessageUploadParams{
    let channel:ChannelItem
    let text:String
    let type:MessageType
    let thumbNail:String?
    let videoUrl:String?
    let audioDuration:TimeInterval?
    let audioUrl:String?
    let attachement:MediaAttachment
    let sender:UserItem
    
    var ownerUid:String{
        return sender.id
    }
   
    var thumbnailWidth:CGFloat?{
        guard type == .photo || type == .video else{ return nil}
        return attachement.thumbnail.size.width
    }
    var thumbnailHeight:CGFloat?{
        guard type == .photo || type == .video else{ return nil}
        return attachement.thumbnail.size.height
    }
    
}
