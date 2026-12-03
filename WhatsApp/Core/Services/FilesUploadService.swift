//
//  FilesUploadService.swift
//  WhatsApp
//
//  Created by Apple on 30/11/2026.
//

import SwiftUI
import FirebaseStorage
import Supabase

private enum UploadErrors:Error,LocalizedError{
    case failedToUploadImage(_message:String)
    case failedToUploadFile(_message:String)
    case imageEncodimgFailed
    
    var errorDescription: String?{
        switch self {
        case .failedToUploadImage(let message):
            return message
        case .failedToUploadFile(let message):
            return message
        case .imageEncodimgFailed:
            return "Could not encode the image for upload."
        }
    }
}




protocol FilesUploadManager{
    static var shared:FilesUploadManager{ get }
    func uploadImage(for type:UploadType,image:UIImage)async throws->URL
    func uploadFile(for type:UploadType, fileUrl:URL)async throws->URL
}


final class FirebaseFileUpload: FilesUploadManager{
    static let shared: FilesUploadManager = FirebaseFileUpload()
    
    func uploadImage(for type:UploadType,image: UIImage)async throws->URL{
        guard let imageData = image.jpegData(compressionQuality: 0.5) else{
            throw UploadErrors.imageEncodimgFailed}
        
        do{
            let storageRef = getstorageRef(type: type).child("\(UUID().uuidString).jpg")
            let metadata = StorageMetadata()
            metadata.contentType = type.contentType
            let _ = try await storageRef.putDataAsync(imageData,metadata: metadata)
            return try await storageRef.downloadURL()
        }catch{
            throw UploadErrors.failedToUploadImage(_message: error.localizedDescription)
        }
        
    }
    
    func uploadFile(for type:UploadType,fileUrl: URL)async throws ->URL{
        do{
            let storageRef = getstorageRef(type: type).child(UUID().uuidString)
            let _ = try await storageRef.putFileAsync(from: fileUrl)
            return try await storageRef.downloadURL()
        }catch{
            throw UploadErrors.failedToUploadFile(_message: error.localizedDescription)
        }
    
    }
    
    private func getstorageRef(type:UploadType)->StorageReference{
        switch type {
        case .profilePhoto:
            return FirebaseConstants.StoregeRef.child("user_profile")
        case .photoMessage:
            return FirebaseConstants.StoregeRef.child("phot_message")
        case .videoMessage:
            return FirebaseConstants.StoregeRef.child("video_message")
        case .audioMessage:
            return FirebaseConstants.StoregeRef.child("audio_message")
        }
    }
    
}






final class SuperbaseFileUpload: FilesUploadManager{
    static let shared: FilesUploadManager = SuperbaseFileUpload()
    private init(){}
    
    
    func uploadImage(for type:UploadType,image: UIImage)async throws->URL{
        do{
            guard let imageData = image.jpegData(compressionQuality: 0.5) else{throw UploadErrors.imageEncodimgFailed}
            let storage = try await storage()
            let path = makePath(for: type)
           try await storage.upload(path, data: imageData,options: FileOptions(contentType: type.contentType))
            return try storage.getPublicURL(path: path)
        }catch{
            throw UploadErrors.failedToUploadImage(_message: error.localizedDescription)
        }
        
    }
    
    func uploadFile(for type:UploadType,fileUrl: URL)async throws ->URL{
        do{
            let storage = try await storage()
            let path = makePath(for: type)
            try await storage.upload(path, fileURL: fileUrl, options: FileOptions(contentType:type.contentType))
            return try storage.getPublicURL(path: path)
        }catch{
            throw UploadErrors.failedToUploadFile(_message: error.localizedDescription)
        }
    }
    
    
    private func storage()async throws->StorageFileApi{
      return try await SupabaseClientProvider.shared.client().storage.from("chat-media")
    }
    
    private func makePath(for type: UploadType) -> String {
           "\(type.folder)/\(UUID().uuidString).\(type.fileExtension)"
       }
    
}



enum UploadType {
    case profilePhoto, photoMessage, videoMessage, audioMessage

    var folder: String {
        switch self {
        case .profilePhoto: "user_profile"
        case .photoMessage: "photo_message"
        case .videoMessage: "video_message"
        case .audioMessage: "audio_message"
        }
    }
    var fileExtension: String {
        switch self {
        case .profilePhoto, .photoMessage: "jpg"
        case .videoMessage: "mov"
        case .audioMessage: "m4a"
        }
    }
    var contentType: String {
        switch self {
        case .profilePhoto, .photoMessage: "image/jpeg"
        case .videoMessage: "video/quicktime"
        case .audioMessage: "audio/mp4"
        }
    }
}

/*
 [C:1] Ignoring activation message because no connection exists for 1
 Connection 1: received failure notification
 Connection 1: failed to connect 1:50, reason -1
 Connection 1: encountered error(1:50)
 Task <1321231C-04DD-4BF9-9349-CED6F19AC6D9>.<1> HTTP load failed, 0/0 bytes (error code: -1009 [1:50])
 Task <1321231C-04DD-4BF9-9349-CED6F19AC6D9>.<1> finished with error [-1009] Error Domain=NSURLErrorDomain Code=-1009 "The Internet connection appears to be offline." UserInfo={_kCFStreamErrorCodeKey=50, NSUnderlyingError=0x101f43240 {Error Domain=kCFErrorDomainCFNetwork Code=-1009 "(null)" UserInfo={_kCFStreamErrorDomainKey=1, _kCFStreamErrorCodeKey=50, _NSURLErrorNWResolutionReportKey=Resolved 0 endpoints in 7ms using unknown from cache, _NSURLErrorNWPathKey=unsatisfied (No network route)}}, _NSURLErrorFailingURLSessionTaskErrorKey=LocalDataTask <1321231C-04DD-4BF9-9349-CED6F19AC6D9>.<1>, _NSURLErrorRelatedURLSessionTaskErrorKey=(
     "LocalDataTask <1321231C-04DD-4BF9-9349-CED6F19AC6D9>.<1>"
 ), NSLocalizedDescription=The Internet connection appears to be offline., NSErrorFailingURLStringKey=https://securetoken.googleapis.com/v1/token?key=, NSErrorFailingURLKey=https://securetoken.googleapis.com/v1/token?key=, _kCFStreamErrorDomainKey=1}
 Failed to send CA Event for app launch measurements for ca_event_type: 0 event_name: com.apple.app_launch_measurement.FirstFramePresentationMetric
 Connection 2: received failure notification
 Connection 2: failed to connect 1:50, reason -1
 Connection 2: encountered error(1:50)
 Task <807C5E95-7902-4EFF-B32D-450357082735>.<1> HTTP load failed, 0/0 bytes (error code: -1009 [1:50])
 Task <807C5E95-7902-4EFF-B32D-450357082735>.<1> finished with error [-1009] Error Domain=NSURLErrorDomain Code=-1009 "The Internet connection appears to be offline." UserInfo={_kCFStreamErrorCodeKey=50, NSUnderlyingError=0x102a16f40 {Error Domain=kCFErrorDomainCFNetwork Code=-1009 "(null)" UserInfo={_kCFStreamErrorDomainKey=1, _kCFStreamErrorCodeKey=50, _NSURLErrorNWResolutionReportKey=Resolved 0 endpoints in 1ms using unknown from cache, _NSURLErrorNWPathKey=unsatisfied (No network route)}}, _NSURLErrorFailingURLSessionTaskErrorKey=LocalDataTask <807C5E95-7902-4EFF-B32D-450357082735>.<1>, _NSURLErrorRelatedURLSessionTaskErrorKey=(
     "LocalDataTask <807C5E95-7902-4EFF-B32D-450357082735>.<1>"
 ), NSLocalizedDescription=The Internet connection appears to be offline., NSErrorFailingURLStringKey=https://securetoken.googleapis.com/v1/token?key=, NSErrorFailingURLKey=https://securetoken.googleapis.com/v1/token?key=, _kCFStreamErrorDomainKey=1}
 Failed to send CA Event for app launch measurements for ca_event_type: 1 event_name: com.apple.app_launch_measurement.ExtendedLaunchMetrics
 non-launching port is incompatible with service identifier "com.apple.PointerUI.pointeruid.default-service"
 Connection 3: received failure notification
 Connection 3: failed to connect 1:50, reason -1
 Connection 3: encountered error(1:50)
 Task <5C6E3490-C717-402B-8003-82323180D35B>.<1> HTTP load failed, 0/0 bytes (error code: -1009 [1:50])
 Task <5C6E3490-C717-402B-8003-82323180D35B>.<1> finished with error [-1009] Error Domain=NSURLErrorDomain Code=-1009 "The Internet connection appears to be offline." UserInfo={_kCFStreamErrorCodeKey=50, NSUnderlyingError=0x102a17390 {Error Domain=kCFErrorDomainCFNetwork Code=-1009 "(null)" UserInfo={_kCFStreamErrorDomainKey=1, _kCFStreamErrorCodeKey=50, _NSURLErrorNWResolutionReportKey=Resolved 0 endpoints in 1ms using unknown from cache, _NSURLErrorNWPathKey=unsatisfied (No network route)}}, _NSURLErrorFailingURLSessionTaskErrorKey=LocalDataTask <5C6E3490-C717-402B-8003-82323180D35B>.<1>, _NSURLErrorRelatedURLSessionTaskErrorKey=(
     "LocalDataTask <5C6E3490-C717-402B-8003-82323180D35B>.<1>"
 ), NSLocalizedDescription=The Internet connection appears to be offline., NSErrorFailingURLStringKey=https://securetoken.googleapis.com/v1/token?key=-, NSErrorFailingURLKey=https://securetoken.googleapis.com/v1/token?key=-, _kCFStreamErrorDomainKey=1}
 Connection 4: received failure notification
 Connection 4: failed to connect 1:50, reason -1
 Connection 4: encountered error(1:50)
 Task <6F47E05B-3AFC-4771-8C26-1B8ECD3CCC4E>.<1> HTTP load failed, 0/0 bytes (error code: -1009 [1:50])
 Task <6F47E05B-3AFC-4771-8C26-1B8ECD3CCC4E>.<1> finished with error [-1009] Error Domain=NSURLErrorDomain Code=-1009 "The Internet connection appears to be offline." UserInfo={_kCFStreamErrorCodeKey=50, NSUnderlyingError=0x101f400c0 {Error Domain=kCFErrorDomainCFNetwork Code=-1009 "(null)" UserInfo={_kCFStreamErrorDomainKey=1, _kCFStreamErrorCodeKey=50, _NSURLErrorNWResolutionReportKey=Resolved 0 endpoints in 0ms using unknown from cache, _NSURLErrorNWPathKey=unsatisfied (No network route)}}, _NSURLErrorFailingURLSessionTaskErrorKey=LocalDataTask <6F47E05B-3AFC-4771-8C26-1B8ECD3CCC4E>.<1>, _NSURLErrorRelatedURLSessionTaskErrorKey=(
     "LocalDataTask <6F47E05B-3AFC-4771-8C26-1B8ECD3CCC4E>.<1>"
 ), NSLocalizedDescription=The Internet connection appears to be offline., NSErrorFailingURLStringKey=https://securetoken.googleapis.com/v1/token?key=-, NSErrorFailingURLKey=https://securetoken.googleapis.com/v1/token?key=-, _kCFStreamErrorDomainKey=1}
 Connection 5: received failure notification
 Connection 5: failed to connect 1:50, reason -1
 Connection 5: encountered error(1:50)
 Task <A51A01D0-49AE-44EF-9EEA-C90BB65125E4>.<1> HTTP load failed, 0/0 bytes (error code: -1009 [1:50])
 Task <A51A01D0-49AE-44EF-9EEA-C90BB65125E4>.<1> finished with error [-1009] Error Domain=NSURLErrorDomain Code=-1009 "The Internet connection appears to be offline." UserInfo={_kCFStreamErrorCodeKey=50, NSUnderlyingError=0x102a17630 {Error Domain=kCFErrorDomainCFNetwork Code=-1009 "(null)" UserInfo={_kCFStreamErrorDomainKey=1, _kCFStreamErrorCodeKey=50, _NSURLErrorNWResolutionReportKey=Resolved 0 endpoints in 5ms using unknown from cache, _NSURLErrorNWPathKey=unsatisfied (No network route)}}, _NSURLErrorFailingURLSessionTaskErrorKey=LocalDataTask <A51A01D0-49AE-44EF-9EEA-C90BB65125E4>.<1>, _NSURLErrorRelatedURLSessionTaskErrorKey=(
     "LocalDataTask <A51A01D0-49AE-44EF-9EEA-C90BB65125E4>.<1>"
 ), NSLocalizedDescription=The Internet connection appears to be offline., NSErrorFailingURLStringKey=https://securetoken.googleapis.com/v1/token?key= NSErrorFailingURLKey=https://securetoken.googleapis.com/v1/token?key=, _kCFStreamErrorDomainKey=1}
 Connection 6: received failure notification
 Connection 6: failed to connect 1:50, reason -1
 Connection 6: encountered error(1:50)
 Task <085FCEC4-765B-4902-A8F9-D6B2D3D9BD73>.<1> HTTP load failed, 0/0 bytes (error code: -1009 [1:50])
 Task <085FCEC4-765B-4902-A8F9-D6B2D3D9BD73>.<1> finished with error [-1009] Error Domain=NSURLErrorDomain Code=-1009 "The Internet connection appears to be offline." UserInfo={_kCFStreamErrorCodeKey=50, NSUnderlyingError=0x101c93ae0 {Error Domain=kCFErrorDomainCFNetwork Code=-1009 "(null)" UserInfo={_kCFStreamErrorDomainKey=1, _kCFStreamErrorCodeKey=50, _NSURLErrorNWResolutionReportKey=Resolved 0 endpoints in 1ms using unknown from cache, _NSURLErrorNWPathKey=unsatisfied (No network route)}}, _NSURLErrorFailingURLSessionTaskErrorKey=LocalDataTask <085FCEC4-765B-4902-A8F9-D6B2D3D9BD73>.<1>, _NSURLErrorRelatedURLSessionTaskErrorKey=(
     "LocalDataTask <085FCEC4-765B-4902-A8F9-D6B2D3D9BD73>.<1>"
 ), NSLocalizedDescription=The Internet connection appears to be offline., NSErrorFailingURLStringKey=https://securetoken.googleapis.com/v1/token?key=-, NSErrorFailingURLKey=https://securetoken.googleapis.com/v1/token?key=-, _kCFStreamErrorDomainKey=1}
 Connection 7: received failure notification
 Connection 7: failed to connect 1:50, reason -1
 Connection 7: encountered error(1:50)
 Task <E300C807-52EB-492B-AD02-EA174682D4D9>.<1> HTTP load failed, 0/0 bytes (error code: -1009 [1:50])
 Task <E300C807-52EB-492B-AD02-EA174682D4D9>.<1> finished with error [-1009] Error Domain=NSURLErrorDomain Code=-1009 "The Internet connection appears to be offline." UserInfo={_kCFStreamErrorCodeKey=50, NSUnderlyingError=0x10297b900 {Error Domain=kCFErrorDomainCFNetwork Code=-1009 "(null)" UserInfo={_kCFStreamErrorDomainKey=1, _kCFStreamErrorCodeKey=50, _NSURLErrorNWResolutionReportKey=Resolved 0 endpoints in 1ms using unknown from cache, _NSURLErrorNWPathKey=unsatisfied (No network route)}}, _NSURLErrorFailingURLSessionTaskErrorKey=LocalDataTask <E300C807-52EB-492B-AD02-EA174682D4D9>.<1>, _NSURLErrorRelatedURLSessionTaskErrorKey=(
     "LocalDataTask <E300C807-52EB-492B-AD02-EA174682D4D9>.<1>"
 ), NSLocalizedDescription=The Internet connection appears to be offline., NSErrorFailingURLStringKey=https://securetoken.googleapis.com/v1/token?key=-, NSErrorFailingURLKey=https://securetoken.googleapis.com/v1/token?key=-, _kCFStreamErrorDomainKey=1}
 Connection 8: received failure notification
 Connection 8: failed to connect 1:50, reason -1
 Connection 8: encountered error(1:50)
 Task <B92A65FD-95DC-4513-8824-B89CD3797C36>.<1> HTTP load failed, 0/0 bytes (error code: -1009 [1:50])
 Task <B92A65FD-95DC-4513-8824-B89CD3797C36>.<1> finished with error [-1009] Error Domain=NSURLErrorDomain Code=-1009 "The Internet connection appears to be offline." UserInfo={_kCFStreamErrorCodeKey=50, NSUnderlyingError=0x101c932a0 {Error Domain=kCFErrorDomainCFNetwork Code=-1009 "(null)" UserInfo={_kCFStreamErrorDomainKey=1, _kCFStreamErrorCodeKey=50, _NSURLErrorNWResolutionReportKey=Resolved 0 endpoints in 1ms using unknown from cache, _NSURLErrorNWPathKey=unsatisfied (No network route)}}, _NSURLErrorFailingURLSessionTaskErrorKey=LocalDataTask <B92A65FD-95DC-4513-8824-B89CD3797C36>.<1>, _NSURLErrorRelatedURLSessionTaskErrorKey=(
     "LocalDataTask <B92A65FD-95DC-4513-8824-B89CD3797C36>.<1>"
 ), NSLocalizedDescription=The Internet connection appears to be offline., NSErrorFailingURLStringKey=https://securetoken.googleapis.com/v1/token?key= NSErrorFailingURLKey=https://securetoken.googleapis.com/v1/token?key=, _kCFStreamErrorDomainKey=1}
 */
