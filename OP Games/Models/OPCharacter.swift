//
//  OPCharacter.swift
//  OP Games
//
//  Created by Diego Balbi on 3/25/26.
//


//
//  OPCharacter.swift
//  OP Games
//

import Foundation
import FirebaseFirestore

struct OPCharacter: Identifiable, Equatable {
    let id: String
    let slug: String

    let identity: Identity
    let profile: Profile
    let media: Media
    let images: Images
    let classification: Classification
    let rarity: Rarity
    let source: Source
    let status: Status

    struct Identity: Equatable {
        let name: String
        let displayName: String
        let series: String
        let gender: String?
        let age: String?
        let bloodType: String?
        let aliases: [String]
        let nicknames: [String]
        let epithet: String?
    }

    struct Profile: Equatable {
        let description: String?
        let occupation: String?
        let affiliations: [String]
        let hometown: String?
        let residence: String?
    }

    struct Media: Equatable {
        let role: String
        let favorites: Int
        let popularityRank: Int?
    }

    struct Images: Equatable {
        let primary: String?
        let thumbnail: String?
        let large: String?
        let medium: String?
    }

    struct Classification: Equatable {
        let tags: [String]
        let isVariant: Bool
        let variantType: String?
        let baseCharacterId: String?
    }

    struct Rarity: Equatable {
        let score: Int
        let calculated: String
        let final: String
        let override: Bool
        let pullWeight: Int
    }

    struct Source: Equatable {
        let jikanId: Int?
        let anilistId: Int?
    }

    struct Status: Equatable {
        let isActive: Bool
        let createdAt: String?
        let updatedAt: String?
    }

    init?(document: DocumentSnapshot) {
        guard let data = document.data() else { return nil }

        let identity = data["identity"] as? [String: Any] ?? [:]
        let profile = data["profile"] as? [String: Any] ?? [:]
        let media = data["media"] as? [String: Any] ?? [:]
        let images = data["images"] as? [String: Any] ?? [:]
        let classification = data["classification"] as? [String: Any] ?? [:]
        let rarity = data["rarity"] as? [String: Any] ?? [:]
        let source = data["source"] as? [String: Any] ?? [:]
        let status = data["status"] as? [String: Any] ?? [:]

        self.id = document.documentID
        self.slug = data["slug"] as? String ?? document.documentID

        self.identity = Identity(
            name: identity["name"] as? String ?? "Unknown Character",
            displayName: identity["displayName"] as? String ?? (identity["name"] as? String ?? "Unknown Character"),
            series: identity["series"] as? String ?? "One Piece",
            gender: identity["gender"] as? String,
            age: identity["age"] as? String,
            bloodType: identity["bloodType"] as? String,
            aliases: identity["aliases"] as? [String] ?? [],
            nicknames: identity["nicknames"] as? [String] ?? [],
            epithet: identity["epithet"] as? String
        )

        self.profile = Profile(
            description: profile["description"] as? String,
            occupation: profile["occupation"] as? String,
            affiliations: profile["affiliations"] as? [String] ?? [],
            hometown: profile["hometown"] as? String,
            residence: profile["residence"] as? String
        )

        self.media = Media(
            role: media["role"] as? String ?? "Unknown",
            favorites: media["favorites"] as? Int ?? 0,
            popularityRank: media["popularityRank"] as? Int
        )

        self.images = Images(
            primary: images["primary"] as? String,
            thumbnail: images["thumbnail"] as? String,
            large: images["large"] as? String,
            medium: images["medium"] as? String
        )

        self.classification = Classification(
            tags: classification["tags"] as? [String] ?? [],
            isVariant: classification["isVariant"] as? Bool ?? false,
            variantType: classification["variantType"] as? String,
            baseCharacterId: classification["baseCharacterId"] as? String
        )

        self.rarity = Rarity(
            score: rarity["score"] as? Int ?? 0,
            calculated: rarity["calculated"] as? String ?? "Common",
            final: rarity["final"] as? String ?? "Common",
            override: rarity["override"] as? Bool ?? false,
            pullWeight: rarity["pullWeight"] as? Int ?? 0
        )

        self.source = Source(
            jikanId: source["jikanId"] as? Int,
            anilistId: source["anilistId"] as? Int
        )

        self.status = Status(
            isActive: status["isActive"] as? Bool ?? true,
            createdAt: status["createdAt"] as? String,
            updatedAt: status["updatedAt"] as? String
        )
    }

    var bestImageURL: String {
        images.thumbnail ??
        images.primary ??
        images.medium ??
        images.large ??
        ""
    }

    var displayTitle: String {
        identity.displayName.isEmpty ? identity.name : identity.displayName
    }
}