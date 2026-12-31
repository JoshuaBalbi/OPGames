//
//  FriendProfileViewModel.swift
//  OP Games
//
//  Created by Joshua Balbi on 3/21/26.
//


import Foundation
import FirebaseFirestore

@MainActor
final class FriendProfileViewModel: ObservableObject {
    @Published var profile: UserProfile?
    @Published var isLoading = false
    @Published var errorMessage = ""

    @Published var favoriteCharacterImageURL: String? = nil
    @Published var favoriteCharacterDisplayName: String? = nil

    private let service = UserDataService.shared
    private let db = Firestore.firestore()

    func load(username: String) async {
        isLoading = true
        errorMessage = ""
        favoriteCharacterImageURL = nil
        favoriteCharacterDisplayName = nil

        defer { isLoading = false }

        do {
            let loadedProfile = try await service.fetchUserProfile(username: username)
            profile = loadedProfile
            await loadFavoriteCharacter(for: loadedProfile.favoriteCharacterID)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func loadFavoriteCharacter(for favoriteCharacterID: String?) async {
        favoriteCharacterImageURL = nil
        favoriteCharacterDisplayName = nil

        guard let favoriteCharacterID,
              !favoriteCharacterID.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return
        }

        do {
            let snapshot = try await db.collection("characters")
                .document(favoriteCharacterID)
                .getDocument()

            guard let character = OPCharacter(document: snapshot) else {
                return
            }

            let rawName = character.identity.name.trimmingCharacters(in: .whitespacesAndNewlines)
            let rawDisplayName = character.identity.displayName.trimmingCharacters(in: .whitespacesAndNewlines)

            let chosenName = rawName.isEmpty ? rawDisplayName : rawName
            favoriteCharacterDisplayName = shortDisplayName(from: chosenName)

            let imageURL = character.bestImageURL.trimmingCharacters(in: .whitespacesAndNewlines)
            favoriteCharacterImageURL = imageURL.isEmpty ? nil : imageURL
        } catch {
            print("Failed to fetch friend's favorite character: \(error.localizedDescription)")
            favoriteCharacterImageURL = nil
            favoriteCharacterDisplayName = nil
        }
    }

    private func shortDisplayName(from fullName: String) -> String {
        let trimmed = fullName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return "Unknown" }

        let parts = trimmed
            .split(separator: " ")
            .map(String.init)
            .filter { !$0.isEmpty }

        guard !parts.isEmpty else { return trimmed }
        if parts.count == 1 { return trimmed }

        let ignoredTrailingTokens: Set<String> = [
            "d", "d.", "v", "v.", "de", "da", "di", "of", "the"
        ]

        for part in parts.reversed() {
            let cleaned = part
                .trimmingCharacters(in: .punctuationCharacters)
                .lowercased()

            if cleaned.count <= 1 { continue }
            if ignoredTrailingTokens.contains(cleaned) { continue }

            return part.trimmingCharacters(in: .punctuationCharacters)
        }

        return parts.last?.trimmingCharacters(in: .punctuationCharacters) ?? trimmed
    }

    func bountyDisplay(_ value: Int) -> String {
        guard value > 0 else { return "-" }
        return "$\(value.formatted(.number.grouping(.automatic)))"
    }

    func crewDisplay(_ totalDays: Int) -> String {
        guard totalDays > 0 else { return "-" }

        let years = totalDays / 365
        let months = (totalDays % 365) / 30
        let days = (totalDays % 365) % 30

        var parts: [String] = []
        if years > 0 { parts.append("\(years)y") }
        if months > 0 { parts.append("\(months)m") }
        if days > 0 || parts.isEmpty { parts.append("\(days)d") }

        return parts.joined(separator: ", ")
    }
}
