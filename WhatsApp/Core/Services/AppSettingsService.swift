//
//  AppSettingsService.swift
//  WhatsApp
//
//  Created by Apple on 01/12/2026.
//

import SwiftUI
import Combine
import Firebase


enum AppSettingsError:Error{
    case failedToLoadSettings(_message:String)
    case invalidSettings
}


final class AppSettingsService{
    static let shared = AppSettingsService()
    private init(){}
    
    func fetchAppSettings() async throws->AppSettings{
        try await withCheckedThrowingContinuation { continuation in
            FirebaseConstants.SettingsReference.observeSingleEvent(of: .value) { snapshot in
                guard let settingsDict = snapshot.value as? [String: Any]else {
                    continuation.resume(throwing: AppSettingsError.invalidSettings)
                    return
                }
                let appSettings = AppSettings(dict: settingsDict)
                continuation.resume(returning: appSettings)
            } withCancel: { error in
        
                continuation.resume(throwing: AppSettingsError.failedToLoadSettings(_message: error.localizedDescription))
            }
       }
       

    }
    
    
}
