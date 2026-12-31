//
//  RewardService.swift
//  OP Games
//
//  Created by Diego Balbi on 3/25/26.
//

//import Foundation
//import FirebaseAuth
//import FirebaseFirestore
//
//@MainActor
//final class RewardService {
//    static let shared = RewardService()
//
//    private let db = Firestore.firestore()
//    private let rewardCost = 5
//
//    private init() {}
//
//    struct RewardResult {
//        let collected: CollectedRewardCharacter
//        let master: OPCharacter
//    }
//
//    func claimReward() async throws -> RewardResult {
//        guard let uid = Auth.auth().currentUser?.uid else {
//            throw NSError(
//                domain: "RewardService",
//                code: 401,
//                userInfo: [NSLocalizedDescriptionKey: "No authenticated user found."]
//            )
//        }
//
//        let chosenCharacter = try await chooseRandomRewardCharacter(for: uid)
//
//        let userRef = db.collection("users").document(uid)
//        let collectionRef = userRef.collection("collections").document()
//
//        let displayName = chosenCharacter.identity.displayName
//        let name = chosenCharacter.identity.name
//        let imageUrl = chosenCharacter.bestImageURL
//        let rarity = chosenCharacter.rarity.final
//        let now = Date()
//
//        try await db.runTransaction { transaction, errorPointer in
//            let snapshot: DocumentSnapshot
//
//            do {
//                snapshot = try transaction.getDocument(userRef)
//            } catch {
//                errorPointer?.pointee = error as NSError
//                return nil
//            }
//
//            let currentCoins = snapshot.data()?["coins"] as? Int ?? 0
//            guard currentCoins >= self.rewardCost else {
//                errorPointer?.pointee = NSError(
//                    domain: "RewardService",
//                    code: 400,
//                    userInfo: [NSLocalizedDescriptionKey: "You need 5 coins to claim a reward."]
//                )
//                return nil
//            }
//
//            transaction.setData([
//                "characterId": chosenCharacter.id,
//                "name": name,
//                "displayName": displayName,
//                "imageUrl": imageUrl,
//                "rarity": rarity,
//                "acquiredAt": Timestamp(date: now)
//            ], forDocument: collectionRef)
//
//            transaction.updateData([
//                "coins": currentCoins - self.rewardCost,
//                "totalCoinsSpent": FieldValue.increment(Int64(self.rewardCost)),
//                "totalCharactersCollected": FieldValue.increment(Int64(1)),
//                "lastRewardUnlockedAt": Timestamp(date: now)
//            ], forDocument: userRef)
//
//            return nil
//        }
//
//        let collected = CollectedRewardCharacter(
//            id: collectionRef.documentID,
//            characterId: chosenCharacter.id,
//            name: name,
//            displayName: displayName,
//            imageUrl: imageUrl,
//            rarity: rarity,
//            acquiredAt: now,
//            masterCharacter: chosenCharacter
//        )
//
//        return RewardResult(collected: collected, master: chosenCharacter)
//    }
//
//    private func chooseRandomRewardCharacter(for uid: String) async throws -> OPCharacter {
//        let rolledRarity = rollRewardRarity()
//
//        let ownedSnapshot = try await db.collection("users")
//            .document(uid)
//            .collection("collections")
//            .getDocuments()
//
//        let ownedIDs = Set(
//            ownedSnapshot.documents.compactMap { $0.data()["characterId"] as? String }
//        )
//
//        let raritySnapshot = try await db.collection("characters")
//            .whereField("rarity.final", isEqualTo: rolledRarity)
//            .whereField("status.isActive", isEqualTo: true)
//            .getDocuments()
//
//        let exactPool = raritySnapshot.documents.compactMap { OPCharacter(document: $0) }
//        let unownedExactPool = exactPool.filter { !ownedIDs.contains($0.id) }
//
//        if let chosen = unownedExactPool.randomElement() ?? exactPool.randomElement() {
//            return chosen
//        }
//
//        let fallbackSnapshot = try await db.collection("characters")
//            .whereField("status.isActive", isEqualTo: true)
//            .getDocuments()
//
//        let fallbackPool = fallbackSnapshot.documents.compactMap { OPCharacter(document: $0) }
//        let unownedFallbackPool = fallbackPool.filter { !ownedIDs.contains($0.id) }
//
//        guard let chosen = unownedFallbackPool.randomElement() ?? fallbackPool.randomElement() else {
//            throw NSError(
//                domain: "RewardService",
//                code: 404,
//                userInfo: [NSLocalizedDescriptionKey: "No characters available to claim."]
//            )
//        }
//
//        return chosen
//    }
//
//    private func rollRewardRarity() -> String {
//        let roll = Double.random(in: 0..<1)
//
//        if roll < 0.40 { return "Common" }
//        if roll < 0.62 { return "Uncommon" }
//        if roll < 0.82 { return "Rare" }
//        if roll < 0.94 { return "Epic" }
//        if roll < 0.99 { return "Legendary" }
//        return "Mythic"
//    }
//}
//
//private extension CollectedRewardCharacter {
//    init(
//        id: String,
//        characterId: String,
//        name: String,
//        displayName: String,
//        imageUrl: String,
//        rarity: String,
//        acquiredAt: Date,
//        masterCharacter: OPCharacter?
//    ) {
//        self.id = id
//        self.characterId = characterId
//        self.name = name
//        self.displayName = displayName
//        self.imageUrl = imageUrl
//        self.rarity = rarity
//        self.acquiredAt = acquiredAt
//        self.masterCharacter = masterCharacter
//    }
//}


import Foundation
import FirebaseAuth
import FirebaseFirestore

@MainActor
final class RewardService {
    static let shared = RewardService()

    private let db = Firestore.firestore()
    private let rewardCost = 5

    private init() {}

    struct RewardResult {
        let characterId: String
        let name: String
        let displayName: String
        let imageUrl: String
        let rarity: String
    }

    func claimReward() async throws -> RewardResult {
        guard let uid = Auth.auth().currentUser?.uid else {
            throw NSError(
                domain: "RewardService",
                code: 401,
                userInfo: [NSLocalizedDescriptionKey: "No authenticated user found."]
            )
        }

        let chosenCharacter = try await chooseRandomRewardCharacter(for: uid)

        let userRef = db.collection("users").document(uid)
        let collectionRef = userRef.collection("collections").document()

        let rawName = chosenCharacter.identity.name.trimmingCharacters(in: .whitespacesAndNewlines)
        let rawDisplayName = chosenCharacter.identity.displayName.trimmingCharacters(in: .whitespacesAndNewlines)

        let name = rawName.isEmpty ? "Unknown Character" : rawName
        let displayName = rawDisplayName.isEmpty ? name : rawDisplayName
        let imageUrl = chosenCharacter.bestImageURL
        let rarity = chosenCharacter.rarity.final
        let now = Date()

        try await db.runTransaction { transaction, errorPointer in
            let userSnapshot: DocumentSnapshot

            do {
                userSnapshot = try transaction.getDocument(userRef)
            } catch {
                errorPointer?.pointee = error as NSError
                return nil
            }

            let currentCoins = userSnapshot.data()?["coins"] as? Int ?? 0
            guard currentCoins >= self.rewardCost else {
                errorPointer?.pointee = NSError(
                    domain: "RewardService",
                    code: 400,
                    userInfo: [NSLocalizedDescriptionKey: "You need 5 coins to claim a reward."]
                )
                return nil
            }

            transaction.setData([
                "characterId": chosenCharacter.id,
                "name": name,
                "displayName": displayName,
                "imageUrl": imageUrl,
                "rarity": rarity,
                "acquiredAt": Timestamp(date: now)
            ], forDocument: collectionRef)

            transaction.updateData([
                "coins": currentCoins - self.rewardCost,
                "totalCoinsSpent": FieldValue.increment(Int64(self.rewardCost)),
                "totalCharactersCollected": FieldValue.increment(Int64(1)),
                "lastRewardUnlockedAt": Timestamp(date: now),
                "charactersCollected": FieldValue.arrayUnion([[
                    "id": chosenCharacter.id,
                    "name": displayName,
                    "collectedAt": Timestamp(date: now),
                    "infoURL": "",
                    "rarity": self.mapToProfileRarity(rarity),
                    "imageURL": imageUrl
                ]])
            ], forDocument: userRef)

            return nil
        }

        return RewardResult(
            characterId: chosenCharacter.id,
            name: name,
            displayName: displayName,
            imageUrl: imageUrl,
            rarity: rarity
        )
    }

    private func chooseRandomRewardCharacter(for uid: String) async throws -> OPCharacter {
        let rolledRarity = rollRewardRarity()

        let ownedSnapshot = try await db.collection("users")
            .document(uid)
            .collection("collections")
            .getDocuments()

        let ownedIDs = Set(
            ownedSnapshot.documents.compactMap { $0.data()["characterId"] as? String }
        )

        let raritySnapshot = try await db.collection("characters")
            .whereField("rarity.final", isEqualTo: rolledRarity)
            .whereField("status.isActive", isEqualTo: true)
            .getDocuments()

        let exactPool = raritySnapshot.documents.compactMap { OPCharacter(document: $0) }
        let unownedExactPool = exactPool.filter { !ownedIDs.contains($0.id) }

        if let chosen = unownedExactPool.randomElement() ?? exactPool.randomElement() {
            return chosen
        }

        let fallbackSnapshot = try await db.collection("characters")
            .whereField("status.isActive", isEqualTo: true)
            .getDocuments()

        let fallbackPool = fallbackSnapshot.documents.compactMap { OPCharacter(document: $0) }
        let unownedFallbackPool = fallbackPool.filter { !ownedIDs.contains($0.id) }

        guard let chosen = unownedFallbackPool.randomElement() ?? fallbackPool.randomElement() else {
            throw NSError(
                domain: "RewardService",
                code: 404,
                userInfo: [NSLocalizedDescriptionKey: "No characters available to claim."]
            )
        }

        return chosen
    }

    private func rollRewardRarity() -> String {
        let roll = Double.random(in: 0..<1)

        if roll < 0.40 { return "Common" }
        if roll < 0.62 { return "Uncommon" }
        if roll < 0.82 { return "Rare" }
        if roll < 0.94 { return "Epic" }
        if roll < 0.99 { return "Legendary" }
        return "Mythic"
    }

    private func mapToProfileRarity(_ rarity: String) -> String {
        switch rarity {
        case "Common", "Uncommon":
            return "common"
        case "Rare":
            return "rare"
        case "Epic":
            return "epic"
        case "Legendary", "Mythic":
            return "legendary"
        default:
            return "common"
        }
    }
}
