//
//  FriendsView.swift
//  OP Games
//
//  Created by Diego Balbi on 3/21/26.
//


import SwiftUI

struct FriendsView: View {
    @StateObject private var viewModel = FriendsViewModel()
    @State private var selectedTab = 0

    var body: some View {
        ZStack {
            background

            VStack(spacing: 16) {
                titleSection
                tabPicker
                contentSection
            }
            .padding(.horizontal, 18)
            .padding(.top, 12)
            .padding(.bottom, 12)
        }
        .navigationTitle("Friends")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await viewModel.loadFriendData()
        }
    }

    private var titleSection: some View {
        VStack(spacing: 4) {
            Text("Friends")
                .font(.system(size: 30, weight: .heavy))
                .foregroundStyle(.white)

            Text("Build your pirate circle")
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(Color.white.opacity(0.75))
        }
    }

    private var tabPicker: some View {
        HStack(spacing: 10) {
            segmentedButton(title: "My Friends", isSelected: selectedTab == 0) {
                selectedTab = 0
            }

            segmentedButton(title: "Requests & Search", isSelected: selectedTab == 1) {
                selectedTab = 1
            }
        }
    }

    @ViewBuilder
    private var contentSection: some View {
        if viewModel.isLoading {
            Spacer()
            ProgressView()
                .tint(.white)
            Spacer()
        } else {
            if selectedTab == 0 {
                friendsTab
            } else {
                requestsTab
            }
        }
    }

    private var friendsTab: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 12) {
                if viewModel.friends.isEmpty {
                    emptyStateCard(text: "No friends yet.")
                } else {
                    ForEach(viewModel.friends, id: \.self) { friend in
                        NavigationLink {
                            FriendProfileView(username: friend)
                        } label: {
                            friendRow(username: friend)
                        }
                        .buttonStyle(.plain)
                        .contextMenu {
                            Button(role: .destructive) {
                                Task { await viewModel.removeFriend(friend) }
                            } label: {
                                Label("Remove Friend", systemImage: "person.fill.xmark")
                            }
                        }
                    }
                }
            }
            .padding(.top, 4)
        }
    }

    private var requestsTab: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 16) {
                sectionCard(title: "Received Requests") {
                    if viewModel.receivedRequests.isEmpty {
                        Text("No incoming requests.")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(Color.white.opacity(0.75))
                    } else {
                        VStack(spacing: 10) {
                            ForEach(viewModel.receivedRequests, id: \.self) { request in
                                receivedRequestRow(username: request)
                            }
                        }
                    }
                }

                sectionCard(title: "Sent Requests") {
                    if viewModel.sentRequests.isEmpty {
                        Text("No sent requests.")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(Color.white.opacity(0.75))
                    } else {
                        VStack(spacing: 10) {
                            ForEach(viewModel.sentRequests, id: \.self) { request in
                                sentRequestRow(username: request)
                            }
                        }
                    }
                }

                sectionCard(title: "Send a Friend Request") {
                    VStack(spacing: 10) {
                        HStack(spacing: 10) {
                            TextField("Enter username", text: $viewModel.searchText)
                                .textFieldStyle(.plain)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                                .foregroundStyle(.white)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 12)
                                .background(
                                    RoundedRectangle(cornerRadius: 14)
                                        .fill(Color.white.opacity(0.08))
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14)
                                        .stroke(Color.white.opacity(0.10), lineWidth: 1.2)
                                )

                            Button {
                                Task { await viewModel.sendFriendRequest() }
                            } label: {
                                Image(systemName: "paperplane.fill")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundStyle(.white)
                                    .frame(width: 46, height: 46)
                                    .background(
                                        Circle()
                                            .fill(
                                                LinearGradient(
                                                    colors: [
                                                        Color(red: 0.49, green: 0.20, blue: 0.72),
                                                        Color(red: 0.76, green: 0.38, blue: 0.86)
                                                    ],
                                                    startPoint: .leading,
                                                    endPoint: .trailing
                                                )
                                            )
                                    )
                                    .overlay(
                                        Circle()
                                            .stroke(Color.yellow.opacity(0.8), lineWidth: 1.5)
                                    )
                            }
                            .buttonStyle(.plain)
                            .disabled(viewModel.actionInProgress)
                        }

                        if let searchError = viewModel.searchError, !searchError.isEmpty {
                            Text(searchError)
                                .font(.system(size: 13, weight: .medium))
                                .foregroundStyle(.red)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                }
            }
            .padding(.top, 4)
        }
    }

    // MARK: - Rows

    private func friendRow(username: String) -> some View {
        HStack(spacing: 12) {
            avatarCircle(for: username)

            VStack(alignment: .leading, spacing: 2) {
                Text(username)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.white)

                Text("View pirate profile")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Color.white.opacity(0.72))
            }

            Spacer()

            Image(systemName: "chevron.right")
                .foregroundStyle(Color.yellow)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color.white.opacity(0.10))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(Color.white.opacity(0.12), lineWidth: 1.5)
        )
    }

    private func receivedRequestRow(username: String) -> some View {
        HStack(spacing: 12) {
            avatarCircle(for: username)

            Text(username)
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(.white)

            Spacer()

            HStack(spacing: 8) {
                Button {
                    Task { await viewModel.acceptRequest(from: username) }
                } label: {
                    Image(systemName: "checkmark")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 34, height: 34)
                        .background(Circle().fill(Color.green))
                }
                .buttonStyle(.plain)
                .disabled(viewModel.actionInProgress)

                Button {
                    Task { await viewModel.rejectRequest(from: username) }
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 34, height: 34)
                        .background(Circle().fill(Color.red))
                }
                .buttonStyle(.plain)
                .disabled(viewModel.actionInProgress)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color.white.opacity(0.10))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(Color.white.opacity(0.12), lineWidth: 1.5)
        )
    }

    private func sentRequestRow(username: String) -> some View {
        HStack(spacing: 12) {
            avatarCircle(for: username)

            VStack(alignment: .leading, spacing: 2) {
                Text(username)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.white)

                Text("Request pending")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Color.white.opacity(0.72))
            }

            Spacer()

            Button {
                Task { await viewModel.cancelSentRequest(to: username) }
            } label: {
                Image(systemName: "minus.circle.fill")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(.gray)
            }
            .buttonStyle(.plain)
            .disabled(viewModel.actionInProgress)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color.white.opacity(0.10))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(Color.white.opacity(0.12), lineWidth: 1.5)
        )
    }

    // MARK: - Reusable UI

    private func sectionCard<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(title)
                .font(.system(size: 20, weight: .heavy))
                .foregroundStyle(.white)

            content()
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white.opacity(0.10))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.white.opacity(0.12), lineWidth: 1.5)
        )
    }

    private func emptyStateCard(text: String) -> some View {
        Text(text)
            .font(.system(size: 15, weight: .medium))
            .foregroundStyle(Color.white.opacity(0.78))
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(Color.white.opacity(0.08))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18)
                    .stroke(Color.white.opacity(0.10), lineWidth: 1.2)
            )
    }

    private func segmentedButton(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(isSelected ? .white : Color.white.opacity(0.82))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(
                            isSelected
                            ? LinearGradient(
                                colors: [
                                    Color(red: 0.49, green: 0.20, blue: 0.72),
                                    Color(red: 0.76, green: 0.38, blue: 0.86)
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                            : LinearGradient(
                                colors: [
                                    Color.white.opacity(0.10),
                                    Color.white.opacity(0.08)
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(isSelected ? Color.yellow.opacity(0.8) : Color.white.opacity(0.12), lineWidth: 1.5)
                )
        }
        .buttonStyle(.plain)
    }

    private func avatarCircle(for username: String) -> some View {
        Circle()
            .fill(Color.white.opacity(0.10))
            .frame(width: 38, height: 38)
            .overlay(
                Text(String(username.prefix(1)).uppercased())
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(Color.yellow)
            )
            .overlay(
                Circle()
                    .stroke(Color.white.opacity(0.12), lineWidth: 1.0)
            )
    }

    private var background: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.10, green: 0.09, blue: 0.18),
                    Color(red: 0.18, green: 0.10, blue: 0.28),
                    Color(red: 0.10, green: 0.10, blue: 0.16)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            RadialGradient(
                colors: [
                    Color.yellow.opacity(0.08),
                    .clear
                ],
                center: .top,
                startRadius: 20,
                endRadius: 380
            )
            .ignoresSafeArea()
        }
    }
}
