//
//  MessageItem.swift
//  WhatsApp
//
//  Created by Apple on 17/10/2026.
//

import SwiftUI
import FirebaseAuth

struct MessageItem:Identifiable{
    var id:String
    var isGroupChat:Bool
    var message:String
    var type:MessageType
    var owner:String
    var sender:UserItem?
    var thumbNail:String?
    
    var direction: MessageDirection{
        let currentUser = Auth.auth().currentUser
        return owner == currentUser?.uid ? .sent : .received
    }
    var timeStamp:Date
    
    var showChatPartnerInfo:Bool{
        return isGroupChat && direction == MessageDirection.received
    }
    
    
}

extension String{
    static let message = "text"
    static let messageOwner = "owner"
    static let messageTimestamp = "timestamp"
    static let messageType = "type"
    static let messageThumbnail = "thumbNail"
    static let messageThumbnailHeight = "thumbNailHeight"
    static let messageThumbnailWidth = "thumbNailWidth"
}

extension MessageItem{
    
    init(id:String,isGroupChat:Bool, dict:[String:Any]){
        self.id = id
        self.isGroupChat = isGroupChat
        self.message = dict[.message] as? String ?? ""
        self.owner =  dict[.messageOwner] as? String ?? ""
        self.type = MessageType(stringText: dict[.messageType] as? String ?? "") ?? MessageType.text
        let time = dict[.messageTimestamp] as? Double ?? 0
        self.timeStamp  = Date(timeIntervalSince1970: time)
        self.thumbNail = dict[.messageThumbnail] as? String? ?? nil
    }
    
    
    
    var background:Color{
        return direction == .sent ? .bubbleGreen : .bubbleWhite
    }
    
    var alignment:Alignment{
        return direction == .sent ? .leading : .trailing
    }
    
    var  horizontalAlignment:Alignment{
        return direction == .sent ? .trailing : .leading
    }
    
    static let messagesStubs = [
        MessageItem(id: UUID().uuidString, isGroupChat:true,message: "Hello There ",type: .text,owner: "1",timeStamp: Date()),
        MessageItem(id: UUID().uuidString,  isGroupChat:false,message: "Hello to sam,  how are you fairing this afternoon ",type: .text,owner: "1",timeStamp: Date()),
        MessageItem(id: UUID().uuidString, isGroupChat:true, message: "Yes iam doing very well concerning swift concurrency so far ", type: .text,owner: "1",timeStamp: Date()),
        MessageItem(id: UUID().uuidString, isGroupChat:false, message: "Ahh Greate to hear this keep pushing",type: .text,owner: "1",timeStamp: Date()),
        MessageItem(id: UUID().uuidString, isGroupChat:true, message: "Check on this photo",type:.photo,owner: "1",timeStamp: Date()),
        MessageItem(id: UUID().uuidString, isGroupChat:false, message: "Check on this photo",type:.photo,owner: "1",timeStamp: Date()),
        MessageItem(id: UUID().uuidString, isGroupChat:true, message: "",type:.audio,owner: "1",timeStamp: Date()),
        MessageItem(id: UUID().uuidString, isGroupChat:true, message: "",type:.audio,owner: "1",timeStamp: Date())
      
    ]
    
}
