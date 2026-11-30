//
//  PhotoPickerItem+Extensions.swift
//  WhatsApp
//
//  Created by Apple on 28/11/2026.
//

import Foundation
import SwiftUI
import PhotosUI

extension PhotosPickerItem{
    
    var isVideo:Bool{
        let videosUTType:[UTType] = [
            .avi,
            .video,
            .movie,
            .mpeg,
            .mpeg2Video,
            .mpeg4Movie,
            .appleProtectedMPEG4Video,
            .quickTimeMovie,
            .audiovisualContent
        ]
        
        return videosUTType.contains(where: supportedContentTypes.contains(_:))
    }
}
