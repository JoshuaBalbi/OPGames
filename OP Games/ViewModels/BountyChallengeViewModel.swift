//
//  BountyChallengeViewModel.swift
//  OP Games
//
//  Created by Joshua Balbi on 3/19/26.
//

import Foundation
import SwiftUI

@MainActor
final class BountyChallengeViewModel: ObservableObject {
    @Published var allData: [String: [BountyCharacter]] = [:]
    @Published var categoryOrder: [String] = []
    @Published var currentChoices: [BountyCharacter] = []
    @Published var selectedCharacters: [BountyCharacter] = []
    @Published var usedCategories: [String] = []
    @Published var showFinalBounty = false
    @Published var isLoading = false
    @Published var errorMessage: String?

    @Published var isSelectionLocked = false
    @Published var recentlyCompletedCategory: String?
    @Published var coinsAwardedThisRun = 0

    private var didAwardCompletionReward = false

    let instructions = "Choose 1 character per round. Remaining categories will reshuffle after each pick."

    func loadData() {
        isLoading = true
        errorMessage = nil

        guard let url = Bundle.main.url(forResource: "bounty_challenge_data", withExtension: "json") else {
            isLoading = false
            errorMessage = "Could not find bounty_challenge_data.json in the app bundle."
            return
        }

        do {
            let data = try Data(contentsOf: url)
            let decoded = try JSONDecoder().decode([String: [BountyCharacter]].self, from: data)

            allData = decoded
            categoryOrder = [
                "Haki",
                "Devil Fruit",
                "DF Mastery",
                "Strength",
                "Intellect",
                "Crew",
                "Ship",
                "Combat Skill",
                "Race",
                "Mentor"
            ]

            restartGame(resetData: false)
            isLoading = false
        } catch {
            isLoading = false
            errorMessage = "Failed to load Bounty Challenge data: \(error.localizedDescription)"
        }
    }

    func loadChoices() {
        var newChoices: [BountyCharacter] = []

        for category in categoryOrder {
            guard let options = allData[category], !options.isEmpty else {
                newChoices.append(BountyCharacter(name: "Missing", bounty: 0))
                continue
            }

            if usedCategories.contains(category) {
                if let selected = selectedCharacter(for: category) {
                    newChoices.append(selected)
                }
            } else if let random = options.randomElement() {
                newChoices.append(random)
            }
        }

        currentChoices = newChoices
    }

    func onCharacterSelected(_ character: BountyCharacter, in category: String) {
        guard !showFinalBounty else { return }
        guard !usedCategories.contains(category) else { return }
        guard !isSelectionLocked else { return }

        isSelectionLocked = true
        recentlyCompletedCategory = category

        withAnimation(.easeInOut(duration: 0.18)) {
            selectedCharacters.append(character)
            usedCategories.append(category)
        }

        if usedCategories.count == categoryOrder.count {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.88)) {
                showFinalBounty = true
            }

            Task {
                await awardCompletionRewardsIfNeeded()
                isSelectionLocked = false
            }
        } else {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.20) { [weak self] in
                guard let self else { return }
                self.loadChoices()
                self.isSelectionLocked = false
            }
        }
    }

    func totalBounty() -> Int {
        selectedCharacters.reduce(0) { $0 + $1.bounty }
    }

    func selectedCharacter(for category: String) -> BountyCharacter? {
        guard let options = allData[category] else { return nil }
        return selectedCharacters.first(where: { options.contains($0) })
    }

    func isCategorySelected(_ category: String) -> Bool {
        usedCategories.contains(category)
    }

    func restartGame(resetData: Bool = false) {
        selectedCharacters = []
        usedCategories = []
        currentChoices = []
        showFinalBounty = false
        isSelectionLocked = false
        recentlyCompletedCategory = nil
        coinsAwardedThisRun = 0
        didAwardCompletionReward = false

        if resetData {
            allData = [:]
            categoryOrder = []
        } else {
            loadChoices()
        }
    }

    private func awardCompletionRewardsIfNeeded() async {
        guard !didAwardCompletionReward else { return }
        didAwardCompletionReward = true

        do {
            try await GameStatsService.shared.recordBountyChallengeCompletion(score: totalBounty())
            try await BankService.shared.addCoinToBank()
            coinsAwardedThisRun = 1
        } catch {
            print("Failed to record bounty challenge completion or award coin: \(error.localizedDescription)")
        }
    }
}
