//
//  HomeViewModel.swift
//  OP Games
//
//  Created by Joshua Balbi on 3/19/26.
//

import Foundation
import FirebaseFirestore

enum HomeSection: String, CaseIterable, Identifiable {
    case featured = "Play"
    case progress = "Progress"

    var id: String { rawValue }
}

enum HomeDestination: Equatable {
    case none
    case bountyChallenge
    case crewChallenge
    case connections
    case bountySort
    case trivia
    case collections
    case leaderboard
    case profile
    case friends
    case moreGamesSoon
}

struct HomeButtonItem: Identifiable, Equatable {
    let id = UUID()
    let title: String
    let subtitle: String?
    let systemImage: String
    let destination: HomeDestination
    let section: HomeSection
    let isPrimary: Bool
    let badgeText: String?

    init(
        title: String,
        subtitle: String? = nil,
        systemImage: String,
        destination: HomeDestination,
        section: HomeSection,
        isPrimary: Bool,
        badgeText: String? = nil
    ) {
        self.title = title
        self.subtitle = subtitle
        self.systemImage = systemImage
        self.destination = destination
        self.section = section
        self.isPrimary = isPrimary
        self.badgeText = badgeText
    }
}

@MainActor
final class HomeViewModel: ObservableObject {
    @Published var username: String = "Player"
    @Published var profileImageURL: String? = nil
    @Published var favoriteCharacterName: String? = nil

    private let db = Firestore.firestore()

    @Published var featuredButtons: [HomeButtonItem] = [
        HomeButtonItem(
            title: "Connections",
            subtitle: "Daily puzzle",
            systemImage: "square.grid.2x2.fill",
            destination: .connections,
            section: .featured,
            isPrimary: true
        ),
        HomeButtonItem(
            title: "Bounty Challenge",
            subtitle: "Build the strongest pirate with the highest bounty",
            systemImage: "flame.fill",
            destination: .bountyChallenge,
            section: .featured,
            isPrimary: true
        ),
        HomeButtonItem(
            title: "Build Your Pirate Crew",
            subtitle: "Assemble the best crew to find the One Piece",
            systemImage: "person.3.fill",
            destination: .crewChallenge,
            section: .featured,
            isPrimary: true
        ),
        HomeButtonItem(
            title: "Bounty Sort",
            subtitle: "Order random known pirate bounties correctly",
            systemImage: "arrow.up.arrow.down.circle.fill",
            destination: .bountySort,
            section: .featured,
            isPrimary: true
        ),
        HomeButtonItem(
            title: "Trivia",
            subtitle: "Test your One Piece knowledge",
            systemImage: "questionmark.app.fill",
            destination: .trivia,
            section: .featured,
            isPrimary: true
        ),
        HomeButtonItem(
            title: "More Games Soon",
            subtitle: "New adventures are coming soon",
            systemImage: "sparkles",
            destination: .moreGamesSoon,
            section: .featured,
            isPrimary: true,
            badgeText: "Soon"
        )
    ]

    @Published var progressButtons: [HomeButtonItem] = [
        HomeButtonItem(
            title: "Friends",
            systemImage: "person.2.fill",
            destination: .friends,
            section: .progress,
            isPrimary: false
        ),
        HomeButtonItem(
            title: "Profile",
            systemImage: "person.crop.circle.fill",
            destination: .profile,
            section: .progress,
            isPrimary: false
        ),
        HomeButtonItem(
            title: "Collections",
            systemImage: "shippingbox.fill",
            destination: .collections,
            section: .progress,
            isPrimary: false
        ),
        HomeButtonItem(
            title: "Leaderboard",
            systemImage: "trophy.fill",
            destination: .leaderboard,
            section: .progress,
            isPrimary: false
        )
    ]

    var profileSummaryText: String {
        if let favoriteCharacterName, !favoriteCharacterName.isEmpty {
            return "Captain: \(favoriteCharacterName)"
        } else {
            return "Set sail and start collecting characters"
        }
    }

    func sync(with user: UserProfile?) async {
        guard let user else {
            username = "Player"
            profileImageURL = nil
            favoriteCharacterName = nil
            return
        }

        username = user.username

        guard let favoriteID = user.favoriteCharacterID,
              !favoriteID.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            profileImageURL = nil
            favoriteCharacterName = nil
            return
        }

        await fetchFavoriteCharacter(characterID: favoriteID)
    }

    private func fetchFavoriteCharacter(characterID: String) async {
        do {
            let snapshot = try await db.collection("characters")
                .document(characterID)
                .getDocument()

            guard let character = OPCharacter(document: snapshot) else {
                profileImageURL = nil
                favoriteCharacterName = nil
                return
            }

            let rawName = character.identity.name.trimmingCharacters(in: .whitespacesAndNewlines)
            let rawDisplayName = character.identity.displayName.trimmingCharacters(in: .whitespacesAndNewlines)

            favoriteCharacterName = shortDisplayName(
                from: rawName.isEmpty ? rawDisplayName : rawName
            )

            let imageURL = character.bestImageURL.trimmingCharacters(in: .whitespacesAndNewlines)
            profileImageURL = imageURL.isEmpty ? nil : imageURL

        } catch {
            print("Failed to fetch favorite character: \(error.localizedDescription)")
            profileImageURL = nil
            favoriteCharacterName = nil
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
}
