//
//  ProfileViewModel.swift
//  OP Games
//
//  Created by Diego Balbi on 3/21/26.
//


import Foundation
import FirebaseAuth
import FirebaseFirestore

@MainActor
final class ProfileViewModel: ObservableObject {
    @Published var profile: UserProfile?
    @Published var isLoading = false
    @Published var errorMessage = ""

    @Published var isSavingUsername = false
    @Published var usernameDraft = ""

    @Published var favoriteCharacterImageURL: String? = nil
    @Published var favoriteCharacterDisplayName: String? = nil

    private let db = Firestore.firestore()
    private let auth = Auth.auth()

    func loadProfile() async {
        isLoading = true
        errorMessage = ""

        defer { isLoading = false }

        do {
            guard let uid = auth.currentUser?.uid else {
                errorMessage = "No logged in user."
                return
            }

            let doc = try await db.collection("users").document(uid).getDocument()

            guard let data = doc.data() else {
                errorMessage = "Could not load profile."
                return
            }

            let loaded = UserProfile(id: doc.documentID, data: data)
            profile = loaded
            usernameDraft = loaded.username

            await loadFavoriteCharacter(for: loaded.favoriteCharacterID)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func updateUsername() async {
        guard let currentProfile = profile else { return }

        let trimmed = usernameDraft.trimmingCharacters(in: .whitespacesAndNewlines)
        let newUsernameKey = trimmed.lowercased()
        let oldUsernameKey = currentProfile.username.lowercased()

        guard trimmed.count >= 3, trimmed.count <= 20 else {
            errorMessage = "Username must be 3–20 characters."
            return
        }

        let allowed = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: "_"))
        if trimmed.rangeOfCharacter(from: allowed.inverted) != nil {
            errorMessage = "Username can only contain letters, numbers, and underscores."
            return
        }

        if trimmed == currentProfile.username {
            return
        }

        isSavingUsername = true
        errorMessage = ""

        defer { isSavingUsername = false }

        do {
            guard let uid = auth.currentUser?.uid else { return }

            let newUsernameRef = db.collection("usernames").document(newUsernameKey)
            let oldUsernameRef = db.collection("usernames").document(oldUsernameKey)
            let userRef = db.collection("users").document(uid)

            let existing = try await newUsernameRef.getDocument()
            if existing.exists {
                errorMessage = "That username is already taken."
                return
            }

            let allUsers = try await db.collection("users").getDocuments()

            let batch = db.batch()

            batch.updateData(["username": trimmed], forDocument: userRef)
            batch.setData([
                "uid": uid,
                "username": trimmed,
                "createdAt": Timestamp(date: Date())
            ], forDocument: newUsernameRef)
            batch.deleteDocument(oldUsernameRef)

            for doc in allUsers.documents {
                let data = doc.data()
                guard var friends = data["friends"] as? [String: Any] else { continue }

                var updated = false
                for key in ["accepted", "sent", "received"] {
                    if var names = friends[key] as? [String],
                       let index = names.firstIndex(of: currentProfile.username) {
                        names[index] = trimmed
                        friends[key] = names
                        updated = true
                    }
                }

                if updated {
                    batch.updateData(["friends": friends], forDocument: doc.reference)
                }
            }

            try await batch.commit()
            await loadProfile()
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
            print("Failed to fetch favorite character for profile: \(error.localizedDescription)")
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

    // MARK: - Display Helpers

    var friendPreview: [String] {
        Array(profile?.friends.accepted.prefix(3) ?? [])
    }

    var totalFriends: Int {
        profile?.friends.accepted.count ?? 0
    }

    func bountyDisplay(_ value: Int) -> String {
        guard value > 0 else { return "-" }
        return "$\(value.formatted(.number.grouping(.automatic)))"
    }

    func crewDisplay(_ value: Int) -> String {
        guard value > 0 else { return "-" }

        let years = value / 365
        let months = (value % 365) / 30
        let days = (value % 365) % 30

        var parts: [String] = []
        if years > 0 { parts.append("\(years)y") }
        if months > 0 { parts.append("\(months)m") }
        if days > 0 || parts.isEmpty { parts.append("\(days)d") }
        return parts.joined(separator: ", ")
    }
}
