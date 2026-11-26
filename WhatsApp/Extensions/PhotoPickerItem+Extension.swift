//
//  PhotoPickerItem+Extension.swift
//  WhatsApp
//
//  Created by Apple on 25/11/2026.
//

import SwiftUI
import PhotosUI


extension PhotosPickerItem{
    
    var isVideo:Bool{
        let videoUTType:[UTType] = [
            .avi,
            .video,
            .mpeg,
            .mpeg2Video,
            .mpeg4Movie,
            .appleProtectedMPEG4Video,
            .quickTimeMovie,
            .audiovisualContent,
            .movie
        ]
        return videoUTType.contains(where: supportedContentTypes.contains(_:))
    }
}
