//
//  MediaPickerItem_Types.swift
//  WhatsApp
//
//  Created by Apple on 25/11/2026.
//

import SwiftUI
import UniformTypeIdentifiers



struct VideoPickerTransformer : Transferable{
    let url:URL
    
    static var transferRepresentation: some TransferRepresentation{
        FileRepresentation(contentType: .movie) { exportingTransferable in
            return .init(exportingTransferable.url)
            
        } importing: { importingReceivedTransferredFile  in
            let originalFile = importingReceivedTransferredFile.file
            let uniqueFileName = "\(UUID().uuidString).mov"
            let copiedFile = URL.documentsDirectory.appendingPathComponent( uniqueFileName)
            try FileManager.default.copyItem(at: originalFile, to: copiedFile)
            print("File Path is \(copiedFile)")
            
            return .init(url: copiedFile)
        }

    }
}



struct MediaAttachment:Identifiable{
    let id:String
    let type:MediaAttachmentType
    
    var thumbnail:UIImage{
        switch type {
        case .photo(let thumbnail):
            return thumbnail
        case .video(let thumbnail,_):
            return thumbnail
        case .audio:
            return UIImage()
        }
    }
    var attahmentUrl: URL?{
        switch type {
        case .photo:
            return nil
        case .video(_, let url):
            return url
        case .audio:
            return nil
        }
    }
}

enum MediaAttachmentType:Equatable{
    case photo(thumbnail:UIImage)
    case video(thumbnail:UIImage,URL:URL)
    case audio
    
   
    
    
    static func == (lhs:MediaAttachmentType,rhs:MediaAttachmentType)->Bool{
        switch(lhs,rhs){
        case (.photo, .photo),(.video, .video),(.audio, .audio):
            return true
        default:
            return false
        }
    }
}
