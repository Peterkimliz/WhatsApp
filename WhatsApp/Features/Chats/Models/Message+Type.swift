//
//  Message+Type.swift
//  WhatsApp
//
//  Created by Apple on 29/10/2026.
//

import SwiftUI

enum AdminMessage:String{
    case channelCreated
    case memberAdded
    case memberRemoved
    case memberLeft
    case channelNameUpdated
}


enum MessageType{
    case adminType(type:AdminMessage), text, video, photo,audio
    
    var title:String{
        switch self {
        case .adminType:
            return "admin"
        case .text:
            return "text"
        case .video:
            return "video"
        case .photo:
            return "photo"
        case .audio:
            return "audio"
        }
    }
    
   
}

extension MessageType{
    
   static func == (lhs:MessageType,rhs:MessageType)->Bool{
       switch (lhs,rhs) {
       case (.adminType(let leftAdmin),.adminType(let rightAdmin)):
           return leftAdmin == rightAdmin
       case (.text, .text),
           (.photo, .photo),
           (.video, .video),
           (.audio, .audio):
           return true
        
       default:
           return false
           
           
       }
    }
    
    init?(stringText:String){
        switch stringText {
        case "text":
            self = MessageType.text
        case "video":
            self = MessageType.video
        case "photo":
            self = MessageType.photo
        case "audio":
            self = MessageType.audio
        default:
            if let adminMessageType = AdminMessage(rawValue: stringText){
                self = .adminType(type: adminMessageType)
            }else{
                return nil
            }
            
        }
    }
    
    
}


enum MessageDirection{
    case sent, received
}
