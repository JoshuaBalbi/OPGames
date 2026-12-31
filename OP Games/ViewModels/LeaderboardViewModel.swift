//
//  LeaderboardGame.swift
//  OP Games
//
//  Created by Diego Balbi on 3/21/26.
//


import Foundation
import FirebaseAuth
import FirebaseFirestore

enum LeaderboardGame: String, CaseIterable, Identifiable {
    case bounty = "Bounty"
    case crew = "Crew"

    var id: String { rawValue }

    var firestoreKey: String {
        switch self {
        case .bounty: return "bounty"
        case .crew: return "crew"
        }
    }
}

enum LeaderboardScope: String, CaseIterable, Identifiable {
    case global = "Global"
    case friends = "Friends"

    var id: String { rawValue }
}

enum LeaderboardTimeRange: String, CaseIterable, Identifiable {
    case allTime = "All Time"
    case daily = "Daily"
    case weekly = "Weekly"
    case monthly = "Monthly"

    var id: String { rawValue }

    var firestoreKey: String {
        switch self {
        case .allTime: return "allTime"
        case .daily: return "daily"
        case .weekly: return "weekly"
        case .monthly: return "monthly"
        }
    }
}

struct LeaderboardEntry: Identifiable, Equatable {
    let id = UUID()
    let username: String
    let score: Int
    let rank: Int
    let isCurrentUser: Bool
}

@MainActor
final class LeaderboardViewModel: ObservableObject {
    @Published var selectedGame: LeaderboardGame = .bounty
    @Published var selectedScope: LeaderboardScope = .global
    @Published var selectedTimeRange: LeaderboardTimeRange = .allTime

    @Published var entries: [LeaderboardEntry] = []
    @Published var currentUsername: String?
    @Published var acceptedFriends: [String] = []

    @Published var isLoading = false
    @Published var errorMessage = ""

    private let db = Firestore.firestore()
    private let auth = Auth.auth()

    func loadLeaderboard() async {
        isLoading = true
        errorMessage = ""

        do {
            try await loadCurrentUserFriendData()
            try await fetchEntries()
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    private func loadCurrentUserFriendData() async throws {
        guard let uid = auth.currentUser?.uid else {
            currentUsername = nil
            acceptedFriends = []
            return
        }

        let doc = try await db.collection("users").document(uid).getDocument()
        guard let data = doc.data() else { return }

        currentUsername = data["username"] as? String
        let friendsData = data["friends"] as? [String: Any] ?? [:]
        acceptedFriends = friendsData["accepted"] as? [String] ?? []
    }

    private func fetchEntries() async throws {
        let snapshot = try await db.collection("users").getDocuments()

        let allowedUsernames: Set<String> = {
            guard selectedScope == .friends else { return [] }
            var set = Set(acceptedFriends)
            if let currentUsername {
                set.insert(currentUsername)
            }
            return set
        }()

        var rows: [(username: String, score: Int, isCurrentUser: Bool)] = []

        for doc in snapshot.documents {
            let data = doc.data()
            let username = data["username"] as? String ?? "Unknown"

            if selectedScope == .friends && !allowedUsernames.contains(username) {
                continue
            }

            let highScores = data["highScores"] as? [String: Any] ?? [:]
            let gameScores = highScores[selectedGame.firestoreKey] as? [String: Any] ?? [:]
            let score = gameScores[selectedTimeRange.firestoreKey] as? Int ?? 0

            if score <= 0 { continue }

            rows.append((
                username: username,
                score: score,
                isCurrentUser: username == currentUsername
            ))
        }

        rows.sort {
            switch selectedGame {
            case .bounty:
                return $0.score > $1.score
            case .crew:
                return $0.score < $1.score
            }
        }

        let ranked = rows.enumerated().map { index, row in
            LeaderboardEntry(
                username: row.username,
                score: row.score,
                rank: index + 1,
                isCurrentUser: row.isCurrentUser
            )
        }

        if selectedScope == .friends {
            entries = ranked
        } else {
            if let currentIndex = ranked.firstIndex(where: { $0.isCurrentUser }) {
                if currentIndex < 10 {
                    entries = Array(ranked.prefix(10))
                } else {
                    entries = Array(ranked.prefix(10)) + [ranked[currentIndex]]
                }
            } else {
                entries = Array(ranked.prefix(10))
            }
        }
    }

    func formattedScore(for entry: LeaderboardEntry) -> String {
        switch selectedGame {
        case .bounty:
            return "$\(entry.score.formatted(.number.grouping(.automatic)))"
        case .crew:
            return formatCrewDays(entry.score)
        }
    }

    private func formatCrewDays(_ totalDays: Int) -> String {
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
