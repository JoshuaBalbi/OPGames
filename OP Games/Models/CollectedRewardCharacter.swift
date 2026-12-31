//
//  CollectedRewardCharacter.swift
//  OP Games
//
//  Created by Diego Balbi on 3/25/26.
//

import Foundation
import FirebaseFirestore

struct CollectedRewardCharacter: Identifiable, Equatable {
    let id: String
    let characterId: String
    let name: String
    let displayName: String
    let imageUrl: String
    let rarity: String
    let acquiredAt: Date

    var masterCharacter: OPCharacter?

    init?(document: QueryDocumentSnapshot) {
        let data = document.data()

        guard let characterId = data["characterId"] as? String else { return nil }

        self.id = document.documentID
        self.characterId = characterId
        self.name = data["name"] as? String ?? "Unknown Character"
        self.displayName = data["displayName"] as? String ?? (data["name"] as? String ?? "Unknown Character")
        self.imageUrl = data["imageUrl"] as? String ?? ""
        self.rarity = data["rarity"] as? String ?? "Common"

        if let timestamp = data["acquiredAt"] as? Timestamp {
            self.acquiredAt = timestamp.dateValue()
        } else {
            self.acquiredAt = Date.distantPast
        }

        self.masterCharacter = nil
    }

    var shownName: String {
        let candidates = [
            masterCharacter?.identity.name,
            masterCharacter?.identity.displayName,
            displayName,
            name
        ].compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }
         .filter { !$0.isEmpty }

        for candidate in candidates {
            let shortened = smartShortName(from: candidate)
            if !shortened.isEmpty {
                return shortened
            }
        }

        return "Unknown Character"
    }

    var shownImageUrl: String {
        if let masterCharacter, !masterCharacter.bestImageURL.isEmpty {
            return masterCharacter.bestImageURL
        }
        return imageUrl
    }

    var raritySortRank: Int {
        switch rarity {
        case "Mythic": return 6
        case "Legendary": return 5
        case "Epic": return 4
        case "Rare": return 3
        case "Uncommon": return 2
        case "Common": return 1
        default: return 0
        }
    }

    private func smartShortName(from fullName: String) -> String {
        let trimmed = fullName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return "" }

        let parts = trimmed
            .split(separator: " ")
            .map(String.init)
            .filter { !$0.isEmpty }

        guard !parts.isEmpty else { return "" }
        if parts.count == 1 { return parts[0] }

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
