//
//  CollectionViewModel.swift
//  OP Games
//
//  Created by Joshua Balbi on 3/25/26.
//


import Foundation
import FirebaseFirestore

@MainActor
final class CollectionViewModel: ObservableObject {
    @Published var characters: [CollectedRewardCharacter] = []
    @Published var currentCoins: Int = 0
    @Published var isLoading = false
    @Published var isClaimingReward = false
    @Published var latestReward: RewardService.RewardResult?
    @Published var errorMessage: String?
    @Published var rewardMessage: String?

    private let userId: String
    private let db = Firestore.firestore()

    private var collectionListener: ListenerRegistration?
    private var userListener: ListenerRegistration?

    init(userId: String) {
        self.userId = userId
        listenForUser()
        listenForCollection()
    }

    deinit {
        collectionListener?.remove()
        userListener?.remove()
    }

    func claimReward() async {
        guard !isClaimingReward else { return }

        isClaimingReward = true
        rewardMessage = nil
        latestReward = nil

        do {
            let reward = try await RewardService.shared.claimReward()
            latestReward = reward
        } catch {
            rewardMessage = error.localizedDescription
        }

        isClaimingReward = false
    }

    func dismissRewardReveal() {
        latestReward = nil
    }

    private func listenForUser() {
        userListener = db.collection("users")
            .document(userId)
            .addSnapshotListener { [weak self] snapshot, _ in
                guard let self else { return }
                let data = snapshot?.data() ?? [:]
                self.currentCoins = data["coins"] as? Int ?? 0
            }
    }

    private func listenForCollection() {
        isLoading = true
        errorMessage = nil

        collectionListener = db.collection("users")
            .document(userId)
            .collection("collections")
            .order(by: "acquiredAt", descending: true)
            .addSnapshotListener { [weak self] snapshot, error in
                guard let self else { return }

                if let error {
                    self.isLoading = false
                    self.errorMessage = error.localizedDescription
                    self.characters = []
                    return
                }

                let docs = snapshot?.documents ?? []
                let baseCharacters = docs.compactMap { CollectedRewardCharacter(document: $0) }

                let deduplicatedCharacters = self.deduplicateKeepingNewest(baseCharacters)

                self.characters = deduplicatedCharacters
                self.isLoading = false
                self.errorMessage = nil

                Task {
                    await self.enrichCharacters(deduplicatedCharacters)
                }
            }
    }

    private func deduplicateKeepingNewest(_ characters: [CollectedRewardCharacter]) -> [CollectedRewardCharacter] {
        var uniqueByCharacterID: [String: CollectedRewardCharacter] = [:]

        for character in characters {
            let key = character.characterId

            if let existing = uniqueByCharacterID[key] {
                if character.acquiredAt > existing.acquiredAt {
                    uniqueByCharacterID[key] = character
                }
            } else {
                uniqueByCharacterID[key] = character
            }
        }

        return uniqueByCharacterID.values.sorted { lhs, rhs in
            lhs.acquiredAt > rhs.acquiredAt
        }
    }

    private func enrichCharacters(_ baseCharacters: [CollectedRewardCharacter]) async {
        var enriched: [CollectedRewardCharacter] = []

        for character in baseCharacters {
            do {
                let snapshot = try await db.collection("characters")
                    .document(character.characterId)
                    .getDocument()

                var updated = character
                if let master = OPCharacter(document: snapshot) {
                    updated.masterCharacter = master
                }
                enriched.append(updated)
            } catch {
                enriched.append(character)
            }
        }

        self.characters = enriched.sorted { lhs, rhs in
            lhs.acquiredAt > rhs.acquiredAt
        }
    }
}
