//
//  ContentView.swift
//  OP Games
//
//  Created by Diego Balbi on 3/19/26.
//


import SwiftUI

struct ContentView: View {
    @EnvironmentObject var authVM: AuthViewModel

    var body: some View {
        Group {
            if authVM.isLoggedIn {
                HomeView() // Replace with your real main app view
            } else {
                LoginView() 
            }
        }
    }
}
