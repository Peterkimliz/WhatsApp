//
//  RootScreen.swift
//  WhatsApp
//
//  Created by Apple on 23/10/2026.
//

import SwiftUI

struct RootScreen: View {
    @State private var vm = RootViewModel.shared
    var body: some View {
        
        switch vm.authState{
        case .pending:
            ProgressView()
            
            
        case .loggedIn(let user):
            MainTabView(currentUser: user)
        case .loggedOut:
            SignInScreen()
    
        }
    }
}

#Preview {
    RootScreen()
}
