//
//  Url+Extensions.swift
//  WhatsApp
//
//  Created by Apple on 25/11/2026.
//

import SwiftUI
import AVFoundation

extension URL{
    static var stubUrl:URL{
        return URL(string: "http://google.com")!
    }
    
     func generateVideoThumbnail()async throws->UIImage?{
        let avAsset = AVURLAsset(url: self)
        let generator = AVAssetImageGenerator(asset: avAsset)
        generator.appliesPreferredTrackTransform = true
        let cmTime = CMTime(seconds: 1, preferredTimescale: 60)
        
        return try? await withCheckedThrowingContinuation { continuation in
            generator.generateCGImageAsynchronously(for: cmTime) { cgImage, _, error in
                if let cgImage = cgImage{
                    continuation.resume(returning: UIImage(cgImage: cgImage))
                }else{
                    continuation.resume(throwing: error ?? NSError(domain: "failed", code: 0, userInfo:nil ))
                }
            }
        }
        
    }
}
