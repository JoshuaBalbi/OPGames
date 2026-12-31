//
//  CrewChallengeViewModel.swift
//  OP Games
//
//  Created by Diego Balbi on 3/20/26.
//


//import Foundation
//
//@MainActor
//final class CrewChallengeViewModel: ObservableObject {
//    @Published var allCrewData: [String: [CrewMember]] = [:]
//    @Published var categoryOrder: [String] = []
//    @Published var currentChoices: [CrewChoice] = []
//    @Published var selectedCrew: [CrewChoice] = []
//    @Published var usedCategories: [String] = []
//    @Published var showFinalResult = false
//    @Published var isLoading = false
//    @Published var isTransitioning = false
//    @Published var fadeOpacity = 1.0
//    @Published var errorMessage: String?
//
//    struct CrewChoice: Identifiable, Equatable {
//        let id = UUID()
//        let category: String
//        let member: CrewMember
//    }
//
//    private let fixedCategoryOrder = [
//        "Captain",
//        "Swordsman",
//        "Cook",
//        "Navigator",
//        "Sniper",
//        "Doctor",
//        "Shipwright",
//        "Helmsman",
//        "Archeologist",
//        "Musician"
//    ]
//
//    func loadData() {
//        isLoading = true
//        errorMessage = nil
//
//        guard let url = Bundle.main.url(forResource: "crew_challenge_data", withExtension: "json") else {
//            isLoading = false
//            errorMessage = "Could not find crew_challenge_data.json in the app bundle."
//            return
//        }
//
//        do {
//            let data = try Data(contentsOf: url)
//            let decoded = try JSONDecoder().decode([String: [CrewMember]].self, from: data)
//
//            allCrewData = decoded
//            categoryOrder = fixedCategoryOrder.filter { decoded[$0] != nil }
//
//            restartGame(resetData: false)
//            isLoading = false
//        } catch {
//            isLoading = false
//            errorMessage = "Failed to load Crew Challenge data: \(error.localizedDescription)"
//        }
//    }
//
//    func loadNextChoice() async {
//        if usedCategories.count >= categoryOrder.count {
//            showFinalResult = true
//            return
//        }
//
//        isTransitioning = true
//        fadeOpacity = 0.0
//
//        try? await Task.sleep(nanoseconds: 180_000_000)
//
//        var updatedChoices: [CrewChoice] = []
//
//        for category in categoryOrder {
//            if usedCategories.contains(category) {
//                if let selected = selectedChoice(for: category) {
//                    updatedChoices.append(selected)
//                }
//            } else if let options = allCrewData[category], !options.isEmpty,
//                      let random = options.randomElement() {
//                updatedChoices.append(CrewChoice(category: category, member: random))
//            }
//        }
//
//        currentChoices = updatedChoices
//        fadeOpacity = 1.0
//
//        try? await Task.sleep(nanoseconds: 180_000_000)
//        isTransitioning = false
//    }
//
//    func onMemberSelected(_ choice: CrewChoice) async {
//        guard !isTransitioning else { return }
//        guard !usedCategories.contains(choice.category) else { return }
//
//        selectedCrew.append(choice)
//        usedCategories.append(choice.category)
//
//        if usedCategories.count == categoryOrder.count {
//            showFinalResult = true
//
//            do {
//                try await GameStatsService.shared.recordCrewChallengeCompletion(totalDays: totalDays())
//            } catch {
//                print("Failed to record crew challenge completion: \(error.localizedDescription)")
//            }
//        } else {
//            await loadNextChoice()
//        }
//    }
//
//    func selectedChoice(for category: String) -> CrewChoice? {
//        selectedCrew.first(where: { $0.category == category })
//    }
//
//    func isCategorySelected(_ category: String) -> Bool {
//        usedCategories.contains(category)
//    }
//
//    func totalDays() -> Int {
//        guard !selectedCrew.isEmpty else { return 0 }
//        
//        let total = selectedCrew.reduce(0) { $0 + $1.member.days }
//        return total / selectedCrew.count
//    }
//
//    func formattedAverageTime() -> String {
//        let total = totalDays()
//        let years = total / 365
//        let months = (total % 365) / 30
//        let days = (total % 365) % 30
//
//        var parts: [String] = []
//
//        if years > 0 {
//            parts.append("\(years) year\(years == 1 ? "" : "s")")
//        }
//        if months > 0 {
//            parts.append("\(months) month\(months == 1 ? "" : "s")")
//        }
//        if days > 0 || parts.isEmpty {
//            parts.append("\(days) day\(days == 1 ? "" : "s")")
//        }
//
//        return parts.joined(separator: ", ")
//    }
//
//    func sortedFinalCrew() -> [CrewChoice] {
//        selectedCrew.sorted {
//            guard let lhs = categoryOrder.firstIndex(of: $0.category),
//                  let rhs = categoryOrder.firstIndex(of: $1.category) else {
//                return false
//            }
//            return lhs < rhs
//        }
//    }
//
//    func restartGame(resetData: Bool = false) {
//        selectedCrew = []
//        usedCategories = []
//        currentChoices = []
//        showFinalResult = false
//        fadeOpacity = 1.0
//        isTransitioning = false
//
//        if resetData {
//            allCrewData = [:]
//            categoryOrder = []
//        } else {
//            Task {
//                await loadNextChoice()
//            }
//        }
//    }
//}
//


//
//  CrewChallengeViewModel.swift
//  OP Games
//
//  Created by Diego Balbi on 3/20/26.
//

import Foundation
import SwiftUI

@MainActor
final class CrewChallengeViewModel: ObservableObject {
    @Published var allCrewData: [String: [CrewMember]] = [:]
    @Published var categoryOrder: [String] = []
    @Published var currentChoices: [CrewChoice] = []
    @Published var selectedCrew: [CrewChoice] = []
    @Published var usedCategories: [String] = []
    @Published var showFinalResult = false
    @Published var isLoading = false
    @Published var isTransitioning = false
    @Published var fadeOpacity = 1.0
    @Published var errorMessage: String?

    @Published var recentlyCompletedCategory: String?
    @Published var coinsAwardedThisRun = 0

    private var didAwardCompletionReward = false

    struct CrewChoice: Identifiable, Equatable {
        let id = UUID()
        let category: String
        let member: CrewMember
    }

    private let fixedCategoryOrder = [
        "Captain",
        "Swordsman",
        "Cook",
        "Navigator",
        "Sniper",
        "Doctor",
        "Shipwright",
        "Helmsman",
        "Archeologist",
        "Musician"
    ]

    func loadData() {
        isLoading = true
        errorMessage = nil

        guard let url = Bundle.main.url(forResource: "crew_challenge_data", withExtension: "json") else {
            isLoading = false
            errorMessage = "Could not find crew_challenge_data.json in the app bundle."
            return
        }

        do {
            let data = try Data(contentsOf: url)
            let decoded = try JSONDecoder().decode([String: [CrewMember]].self, from: data)

            allCrewData = decoded
            categoryOrder = fixedCategoryOrder.filter { decoded[$0] != nil }

            restartGame(resetData: false)
            isLoading = false
        } catch {
            isLoading = false
            errorMessage = "Failed to load Crew Challenge data: \(error.localizedDescription)"
        }
    }

    func loadNextChoice() async {
        if usedCategories.count >= categoryOrder.count {
            showFinalResult = true
            return
        }

        isTransitioning = true
        fadeOpacity = 0.0

        try? await Task.sleep(nanoseconds: 160_000_000)

        var updatedChoices: [CrewChoice] = []

        for category in categoryOrder {
            if usedCategories.contains(category) {
                if let selected = selectedChoice(for: category) {
                    updatedChoices.append(selected)
                }
            } else if let options = allCrewData[category],
                      !options.isEmpty,
                      let random = options.randomElement() {
                updatedChoices.append(CrewChoice(category: category, member: random))
            }
        }

        currentChoices = updatedChoices
        fadeOpacity = 1.0

        try? await Task.sleep(nanoseconds: 160_000_000)
        isTransitioning = false
    }

    func onMemberSelected(_ choice: CrewChoice) async {
        guard !isTransitioning else { return }
        guard !usedCategories.contains(choice.category) else { return }

        isTransitioning = true
        recentlyCompletedCategory = choice.category

        withAnimation(.easeInOut(duration: 0.18)) {
            selectedCrew.append(choice)
            usedCategories.append(choice.category)
        }

        if usedCategories.count == categoryOrder.count {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.88)) {
                showFinalResult = true
            }

            await awardCompletionRewardsIfNeeded()
            isTransitioning = false
        } else {
            await loadNextChoice()
        }
    }

    func selectedChoice(for category: String) -> CrewChoice? {
        selectedCrew.first(where: { $0.category == category })
    }

    func isCategorySelected(_ category: String) -> Bool {
        usedCategories.contains(category)
    }

    func totalDays() -> Int {
        guard !selectedCrew.isEmpty else { return 0 }

        let total = selectedCrew.reduce(0) { $0 + $1.member.days }
        return total / selectedCrew.count
    }

    func formattedAverageTime() -> String {
        let total = totalDays()
        let years = total / 365
        let months = (total % 365) / 30
        let days = (total % 365) % 30

        var parts: [String] = []

        if years > 0 {
            parts.append("\(years) year\(years == 1 ? "" : "s")")
        }
        if months > 0 {
            parts.append("\(months) month\(months == 1 ? "" : "s")")
        }
        if days > 0 || parts.isEmpty {
            parts.append("\(days) day\(days == 1 ? "" : "s")")
        }

        return parts.joined(separator: ", ")
    }

    func sortedFinalCrew() -> [CrewChoice] {
        selectedCrew.sorted {
            guard let lhs = categoryOrder.firstIndex(of: $0.category),
                  let rhs = categoryOrder.firstIndex(of: $1.category) else {
                return false
            }
            return lhs < rhs
        }
    }

    func restartGame(resetData: Bool = false) {
        selectedCrew = []
        usedCategories = []
        currentChoices = []
        showFinalResult = false
        fadeOpacity = 1.0
        isTransitioning = false
        recentlyCompletedCategory = nil
        coinsAwardedThisRun = 0
        didAwardCompletionReward = false

        if resetData {
            allCrewData = [:]
            categoryOrder = []
        } else {
            Task {
                await loadNextChoice()
            }
        }
    }

    private func awardCompletionRewardsIfNeeded() async {
        guard !didAwardCompletionReward else { return }
        didAwardCompletionReward = true

        do {
            try await GameStatsService.shared.recordCrewChallengeCompletion(totalDays: totalDays())
            try await BankService.shared.addCoinToBank()
            coinsAwardedThisRun = 1
        } catch {
            print("Failed to record crew challenge completion or award coin: \(error.localizedDescription)")
        }
    }
}
