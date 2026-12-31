//
//  FriendsViewModel.swift
//  OP Games
//
//  Created by Diego Balbi on 3/21/26.
//


import Foundation

@MainActor
final class FriendsViewModel: ObservableObject {
    @Published var friends: [String] = []
    @Published var receivedRequests: [String] = []
    @Published var sentRequests: [String] = []
    @Published var username: String = ""

    @Published var searchText: String = ""
    @Published var searchError: String?
    @Published var isLoading = false
    @Published var actionInProgress = false

    private let service = UserDataService.shared

    func loadFriendData() async {
        isLoading = true
        defer { isLoading = false }

        do {
            let profile = try await service.fetchCurrentUserProfile()
            username = profile.username
            friends = profile.friends.accepted
            receivedRequests = profile.friends.received
            sentRequests = profile.friends.sent
            searchError = nil
        } catch {
            searchError = error.localizedDescription
        }
    }

    func sendFriendRequest() async {
        let targetUsername = searchText.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !targetUsername.isEmpty else {
            searchError = "Enter a username."
            return
        }

        guard targetUsername != username else {
            searchError = "You can’t add yourself."
            return
        }

        guard !friends.contains(targetUsername), !sentRequests.contains(targetUsername) else {
            searchError = "Invalid or duplicate request."
            return
        }

        actionInProgress = true
        defer { actionInProgress = false }

        do {
            try await service.sendFriendRequest(to: targetUsername)
            searchText = ""
            searchError = nil
            await loadFriendData()
        } catch {
            searchError = error.localizedDescription
        }
    }

    func acceptRequest(from username: String) async {
        actionInProgress = true
        defer { actionInProgress = false }

        do {
            try await service.acceptFriendRequest(from: username)
            await loadFriendData()
        } catch {
            searchError = error.localizedDescription
        }
    }

    func rejectRequest(from username: String) async {
        actionInProgress = true
        defer { actionInProgress = false }

        do {
            try await service.rejectFriendRequest(from: username)
            await loadFriendData()
        } catch {
            searchError = error.localizedDescription
        }
    }

    func cancelSentRequest(to username: String) async {
        actionInProgress = true
        defer { actionInProgress = false }

        do {
            try await service.cancelSentRequest(to: username)
            await loadFriendData()
        } catch {
            searchError = error.localizedDescription
        }
    }

    func removeFriend(_ username: String) async {
        actionInProgress = true
        defer { actionInProgress = false }

        do {
            try await service.removeFriend(username: username)
            await loadFriendData()
        } catch {
            searchError = error.localizedDescription
        }
    }
}