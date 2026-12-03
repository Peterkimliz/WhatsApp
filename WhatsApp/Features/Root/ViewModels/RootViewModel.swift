//
//  RootViewModel.swift
//  WhatsApp
//
//  Created by Apple on 23/10/2026.
//

import SwiftUI
import Combine

@Observable
final class  RootViewModel{
    static var shared = RootViewModel()
    
    var authState = AuthState.pending
    
    private(set) var appSettings:AppSettings?
    
    var subscriptions = Set<AnyCancellable>()
    
    
    private init() {
      handleAuthentication()
   
     
    }
    
    deinit{
        subscriptions.forEach { cancellable in
            cancellable.cancel()
        }
        subscriptions.removeAll()
    }
    
  
    
    private func handleAuthentication() {
      AuthService.shared.authState
            .receive(on: DispatchQueue.main)
            .sink { newAuthState in
            self.authState = newAuthState
            }.store(in: &subscriptions)
    }
    
}
