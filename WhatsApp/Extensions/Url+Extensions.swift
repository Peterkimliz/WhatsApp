//
//  Url+Extensions.swift
//  WhatsApp
//
//  Created by Apple on 28/11/2026.
//

import SwiftUI
import AVFoundation

extension URL{
    
    static var stubUrl:URL{
        return URL(string:"http://google.com")!
    }
    
    
     func generateVideoThumbnail()async throws->UIImage?{
         let avAsset = AVURLAsset(url: self)
         let generator = AVAssetImageGenerator(asset: avAsset)
         let time = CMTime(seconds: 1, preferredTimescale: 60)
         
         return  try? await withCheckedThrowingContinuation { continuation in
            generator.generateCGImageAsynchronously(for: time) { cgImage,_ , error in
                if let cgImage = cgImage{
                    continuation.resume(returning: UIImage(cgImage: cgImage))
                }else{
                    continuation.resume(throwing: error ?? NSError(domain: "failed", code: 0, userInfo:nil))
                }
                
            }
        }
    
}
    
}
