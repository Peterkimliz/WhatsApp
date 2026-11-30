//
//  MediaPickerItem_Type.swift
//  WhatsApp
//
//  Created by Apple on 28/11/2026.
//

import SwiftUI
internal import UniformTypeIdentifiers


struct VideoPickerTransferable:Transferable{
    let url:URL
    
    
    static var transferRepresentation: some TransferRepresentation{
        FileRepresentation(contentType: .movie) { exportingTransferable in
            return .init(exportingTransferable.url)
        } importing: { importingReceivedTransferredFile in
            let originalFile = importingReceivedTransferredFile.file
            let uniqueFile = "\(UUID().uuidString).mov"
            let copiedFilePath = URL.documentsDirectory.appendingPathComponent(uniqueFile)
            
            print("Th data is \(originalFile)")
            print("Th data is \(copiedFilePath)")
            
            try FileManager.default.copyItem(at: originalFile, to: copiedFilePath)
            return .init(url: copiedFilePath)
        }

        
        
    }
    
    
}




struct MediaAttachment:Identifiable{
    let id:String
    let type:MediaAttachmentType
    
    var thumbnail:UIImage{
        switch type {
        case .photo(let thumbNail):
            return thumbNail
        case .video(let thumbNail, _):
            return thumbNail
        case .audio:
            return UIImage()
        }
    }
    
    var mediaUrl:URL?{
        switch type {
        case .photo:
            return nil
        case .video(_, let url):
            return url
        case .audio(let url, _):
            return  url
        }
    }
    
}


enum MediaAttachmentType: Equatable{
    case photo(thumbNail:UIImage)
    case video(thumbNail:UIImage,url:URL)
    case audio(url:URL, duration:TimeInterval)
    
    static func == (lhs:MediaAttachmentType, rhs:MediaAttachmentType)->Bool{
        
        switch(lhs,rhs){
        case (.photo,.photo),(.video,.video),(.audio,.audio):
            return true
        default:
            return false
        }
    }
    
}
