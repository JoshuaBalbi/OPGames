//
//  GameStatsService.swift
//  OP Games
//
//  Created by Joshua Balbi on 3/21/26.
//


import Foundation
import FirebaseAuth
import FirebaseFirestore

@MainActor
final class GameStatsService {
    static let shared = GameStatsService()

    private let db = Firestore.firestore()
    private let auth = Auth.auth()

    private init() {}

    // MARK: - Public API

    func recordBountyChallengeCompletion(score: Int) async throws {
        guard let uid = auth.currentUser?.uid else { return }

        let userRef = db.collection("users").document(uid)
        let snapshot = try await userRef.getDocument()

        guard let data = snapshot.data() else { return }

        let profile = UserProfile(id: snapshot.documentID, data: data)
        let today = todayString()

        let updatedStreak = calculateUpdatedStreak(
            lastPlayedDate: profile.gameProgress.bountyChallenge.lastPlayedDate,
            currentStreak: profile.gameProgress.bountyChallenge.currentStreak,
            today: today
        )

        let newDaily = max(profile.highScores.bounty.daily, score)
        let newWeekly = max(profile.highScores.bounty.weekly, score)
        let newMonthly = max(profile.highScores.bounty.monthly, score)
        let newAllTime = max(profile.highScores.bounty.allTime, score)

        try await userRef.updateData([
            "gameProgress.bountyChallenge.playedToday": true,
            "gameProgress.bountyChallenge.lastPlayedDate": today,
            "gameProgress.bountyChallenge.currentStreak": updatedStreak,
            "gameProgress.bountyChallenge.totalPlayed": profile.gameProgress.bountyChallenge.totalPlayed + 1,

            "highScores.bounty.daily": newDaily,
            "highScores.bounty.weekly": newWeekly,
            "highScores.bounty.monthly": newMonthly,
            "highScores.bounty.allTime": newAllTime
        ])
    }

    func recordCrewChallengeCompletion(totalDays: Int) async throws {
        guard let uid = auth.currentUser?.uid else { return }

        let userRef = db.collection("users").document(uid)
        let snapshot = try await userRef.getDocument()

        guard let data = snapshot.data() else { return }

        let profile = UserProfile(id: snapshot.documentID, data: data)
        let today = todayString()

        let updatedStreak = calculateUpdatedStreak(
            lastPlayedDate: profile.gameProgress.crewChallenge.lastPlayedDate,
            currentStreak: profile.gameProgress.crewChallenge.currentStreak,
            today: today
        )

        let currentDaily = profile.highScores.crew.daily
        let currentWeekly = profile.highScores.crew.weekly
        let currentMonthly = profile.highScores.crew.monthly
        let currentAllTime = profile.highScores.crew.allTime

        let newDaily = bestLowerScore(current: currentDaily, candidate: totalDays)
        let newWeekly = bestLowerScore(current: currentWeekly, candidate: totalDays)
        let newMonthly = bestLowerScore(current: currentMonthly, candidate: totalDays)
        let newAllTime = bestLowerScore(current: currentAllTime, candidate: totalDays)

        try await userRef.updateData([
            "gameProgress.crewChallenge.playedToday": true,
            "gameProgress.crewChallenge.lastPlayedDate": today,
            "gameProgress.crewChallenge.currentStreak": updatedStreak,
            "gameProgress.crewChallenge.totalPlayed": profile.gameProgress.crewChallenge.totalPlayed + 1,

            "highScores.crew.daily": newDaily,
            "highScores.crew.weekly": newWeekly,
            "highScores.crew.monthly": newMonthly,
            "highScores.crew.allTime": newAllTime
        ])
    }

    // MARK: - Helpers

    private func bestLowerScore(current: Int, candidate: Int) -> Int {
        if current == 0 { return candidate }
        return min(current, candidate)
    }

    private func calculateUpdatedStreak(lastPlayedDate: String?, currentStreak: Int, today: String) -> Int {
        guard let lastPlayedDate else {
            return 1
        }

        if lastPlayedDate == today {
            return currentStreak
        }

        guard
            let lastDate = dateFromString(lastPlayedDate),
            let todayDate = dateFromString(today)
        else {
            return 1
        }

        let calendar = Calendar.current
        let difference = calendar.dateComponents([.day], from: lastDate, to: todayDate).day ?? 0

        if difference == 1 {
            return currentStreak + 1
        } else {
            return 1
        }
    }

    private func todayString() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: Date())
    }

    private func dateFromString(_ value: String) -> Date? {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.date(from: value)
    }
}
