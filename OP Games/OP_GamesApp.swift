//
//  OP_GamesApp.swift
//  OP Games
//
//  Created by Diego Balbi on 3/19/26.
//

import SwiftUI
import FirebaseCore

@main
struct OPGamesApp: App {
    @StateObject private var authVM = AuthViewModel()

    init() {
        FirebaseApp.configure()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authVM)
        }
    }
}
