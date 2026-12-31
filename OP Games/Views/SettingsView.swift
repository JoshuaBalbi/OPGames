//
//  SettingsView.swift
//  OP Games
//
//  Created by Joshua Balbi on 3/19/26.
//


import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var authVM: AuthViewModel

    var body: some View {
        List {
            Section("Account") {
                HStack {
                    Text("Username")
                    Spacer()
                    Text(authVM.user?.username ?? "Unknown")
                        .foregroundStyle(.secondary)
                }

                HStack {
                    Text("Email")
                    Spacer()
                    Text(authVM.user?.email ?? "Unknown")
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.trailing)
                }
            }

            Section("App") {
                NavigationLink("Notifications") {
                    Text("Notifications settings coming soon")
                        .padding()
                }

                NavigationLink("Appearance") {
                    Text("Appearance settings coming soon")
                        .padding()
                }

                NavigationLink("About") {
                    Text("About page coming soon")
                        .padding()
                }
            }

            Section("Future") {
                Button("Privacy Settings") {
                    // Add later
                }

                Button("Manage Friends") {
                    // Add later
                }

                Button("Support") {
                    // Add later
                }
            }

            Section {
                Button(role: .destructive) {
                    authVM.logout()
                } label: {
                    Text("Log Out")
                }
            }
        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
    }
}

