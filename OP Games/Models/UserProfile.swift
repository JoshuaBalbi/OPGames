//
//  UserProfile.swift
//  OP Games
//
//  Created by Joshua Balbi on 3/19/26.
//


//import Foundation
//import FirebaseFirestore
//
//struct UserProfile: Identifiable, Codable {
//    let id: String
//    let username: String
//    let email: String
//
//    var charactersCollected: [CollectedCharacter]
//
//    var totalCharactersCollected: Int
//    var favoriteCharacterID: String?
//    var lastRewardUnlockedAt: Date?
//
//    var highScores: UserHighScores
//    var gameProgress: UserGameProgress
//
//    var friendIDs: [String]
//    var createdAt: Date?
//
//    init(
//        id: String,
//        username: String,
//        email: String,
//        charactersCollected: [CollectedCharacter] = [],
//        totalCharactersCollected: Int = 0,
//        favoriteCharacterID: String? = nil,
//        lastRewardUnlockedAt: Date? = nil,
//        highScores: UserHighScores = UserHighScores(),
//        gameProgress: UserGameProgress = UserGameProgress(),
//        friendIDs: [String] = [],
//        createdAt: Date? = nil
//    ) {
//        self.id = id
//        self.username = username
//        self.email = email
//        self.charactersCollected = charactersCollected
//        self.totalCharactersCollected = totalCharactersCollected
//        self.favoriteCharacterID = favoriteCharacterID
//        self.lastRewardUnlockedAt = lastRewardUnlockedAt
//        self.highScores = highScores
//        self.gameProgress = gameProgress
//        self.friendIDs = friendIDs
//        self.createdAt = createdAt
//    }
//
//    init(id: String, data: [String: Any]) {
//        self.id = id
//        self.username = data["username"] as? String ?? ""
//        self.email = data["email"] as? String ?? ""
//
//        let rawCharacters = data["charactersCollected"] as? [[String: Any]] ?? []
//        self.charactersCollected = rawCharacters.compactMap { CollectedCharacter(dict: $0) }
//
//        self.totalCharactersCollected = data["totalCharactersCollected"] as? Int ?? self.charactersCollected.count
//        self.favoriteCharacterID = data["favoriteCharacterID"] as? String
//
//        if let timestamp = data["lastRewardUnlockedAt"] as? Timestamp {
//            self.lastRewardUnlockedAt = timestamp.dateValue()
//        } else {
//            self.lastRewardUnlockedAt = nil
//        }
//
//        if let highScoreDict = data["highScores"] as? [String: Any] {
//            self.highScores = UserHighScores(dict: highScoreDict)
//        } else {
//            self.highScores = UserHighScores()
//        }
//
//        if let progressDict = data["gameProgress"] as? [String: Any] {
//            self.gameProgress = UserGameProgress(dict: progressDict)
//        } else {
//            self.gameProgress = UserGameProgress()
//        }
//
//        self.friendIDs = data["friendIDs"] as? [String] ?? []
//
//        if let timestamp = data["createdAt"] as? Timestamp {
//            self.createdAt = timestamp.dateValue()
//        } else {
//            self.createdAt = nil
//        }
//    }
//
//    var asDictionary: [String: Any] {
//        [
//            "username": username,
//            "email": email,
//            "charactersCollected": charactersCollected.map { $0.asDictionary },
//            "totalCharactersCollected": totalCharactersCollected,
//            "favoriteCharacterID": favoriteCharacterID as Any,
//            "lastRewardUnlockedAt": lastRewardUnlockedAt.map { Timestamp(date: $0) } as Any,
//            "highScores": highScores.asDictionary,
//            "gameProgress": gameProgress.asDictionary,
//            "friendIDs": friendIDs,
//            "createdAt": createdAt.map { Timestamp(date: $0) } as Any
//        ]
//    }
//}
//
//struct CollectedCharacter: Identifiable, Codable {
//    let id: String
//    let name: String
//    let collectedAt: Date?
//    let infoURL: String
//    let rarity: CharacterRarity
//    let imageURL: String?
//
//    init(
//        id: String,
//        name: String,
//        collectedAt: Date? = nil,
//        infoURL: String,
//        rarity: CharacterRarity,
//        imageURL: String? = nil
//    ) {
//        self.id = id
//        self.name = name
//        self.collectedAt = collectedAt
//        self.infoURL = infoURL
//        self.rarity = rarity
//        self.imageURL = imageURL
//    }
//
//    init?(dict: [String: Any]) {
//        guard let id = dict["id"] as? String,
//              let name = dict["name"] as? String,
//              let infoURL = dict["infoURL"] as? String,
//              let rarityRaw = dict["rarity"] as? String,
//              let rarity = CharacterRarity(rawValue: rarityRaw) else {
//            return nil
//        }
//
//        self.id = id
//        self.name = name
//        self.infoURL = infoURL
//        self.rarity = rarity
//        self.imageURL = dict["imageURL"] as? String
//
//        if let timestamp = dict["collectedAt"] as? Timestamp {
//            self.collectedAt = timestamp.dateValue()
//        } else {
//            self.collectedAt = nil
//        }
//    }
//
//    var asDictionary: [String: Any] {
//        [
//            "id": id,
//            "name": name,
//            "collectedAt": collectedAt.map { Timestamp(date: $0) } as Any,
//            "infoURL": infoURL,
//            "rarity": rarity.rawValue,
//            "imageURL": imageURL as Any
//        ]
//    }
//}
//
//enum CharacterRarity: String, Codable, CaseIterable {
//    case common
//    case rare
//    case epic
//    case legendary
//    case mythic
//}
//
//struct UserHighScores: Codable {
//    var bountyOrder: ScoreSet
//    var crewChallenge: ScoreSet
//
//    init(
//        bountyOrder: ScoreSet = ScoreSet(),
//        crewChallenge: ScoreSet = ScoreSet()
//    ) {
//        self.bountyOrder = bountyOrder
//        self.crewChallenge = crewChallenge
//    }
//
//    init(dict: [String: Any]) {
//        if let bountyDict = dict["bountyOrder"] as? [String: Any] {
//            self.bountyOrder = ScoreSet(dict: bountyDict)
//        } else {
//            self.bountyOrder = ScoreSet()
//        }
//
//        if let crewDict = dict["crewChallenge"] as? [String: Any] {
//            self.crewChallenge = ScoreSet(dict: crewDict)
//        } else {
//            self.crewChallenge = ScoreSet()
//        }
//    }
//
//    var asDictionary: [String: Any] {
//        [
//            "bountyOrder": bountyOrder.asDictionary,
//            "crewChallenge": crewChallenge.asDictionary
//        ]
//    }
//}
//
//struct ScoreSet: Codable {
//    var daily: Int
//    var monthly: Int
//    var allTime: Int
//
//    init(daily: Int = 0, monthly: Int = 0, allTime: Int = 0) {
//        self.daily = daily
//        self.monthly = monthly
//        self.allTime = allTime
//    }
//
//    init(dict: [String: Any]) {
//        self.daily = dict["daily"] as? Int ?? 0
//        self.monthly = dict["monthly"] as? Int ?? 0
//        self.allTime = dict["allTime"] as? Int ?? 0
//    }
//
//    var asDictionary: [String: Any] {
//        [
//            "daily": daily,
//            "monthly": monthly,
//            "allTime": allTime
//        ]
//    }
//}
//
//struct UserGameProgress: Codable {
//    var connections: ConnectionsTracker
//    var bountyOrder: DailyGameTracker
//    var trivia: DailyGameTracker
//
//    init(
//        connections: ConnectionsTracker = ConnectionsTracker(),
//        bountyOrder: DailyGameTracker = DailyGameTracker(),
//        trivia: DailyGameTracker = DailyGameTracker()
//    ) {
//        self.connections = connections
//        self.bountyOrder = bountyOrder
//        self.trivia = trivia
//    }
//
//    init(dict: [String: Any]) {
//        if let connectionsDict = dict["connections"] as? [String: Any] {
//            self.connections = ConnectionsTracker(dict: connectionsDict)
//        } else {
//            self.connections = ConnectionsTracker()
//        }
//
//        if let bountyDict = dict["bountyOrder"] as? [String: Any] {
//            self.bountyOrder = DailyGameTracker(dict: bountyDict)
//        } else {
//            self.bountyOrder = DailyGameTracker()
//        }
//
//        if let triviaDict = dict["trivia"] as? [String: Any] {
//            self.trivia = DailyGameTracker(dict: triviaDict)
//        } else {
//            self.trivia = DailyGameTracker()
//        }
//    }
//
//    var asDictionary: [String: Any] {
//        [
//            "connections": connections.asDictionary,
//            "bountyOrder": bountyOrder.asDictionary,
//            "trivia": trivia.asDictionary
//        ]
//    }
//}
//
//struct ConnectionsTracker: Codable {
//    var playedToday: Bool
//    var solvedToday: Bool
//    var lastPlayedDate: String?
//    var currentStreak: Int
//
//    init(
//        playedToday: Bool = false,
//        solvedToday: Bool = false,
//        lastPlayedDate: String? = nil,
//        currentStreak: Int = 0
//    ) {
//        self.playedToday = playedToday
//        self.solvedToday = solvedToday
//        self.lastPlayedDate = lastPlayedDate
//        self.currentStreak = currentStreak
//    }
//
//    init(dict: [String: Any]) {
//        self.playedToday = dict["playedToday"] as? Bool ?? false
//        self.solvedToday = dict["solvedToday"] as? Bool ?? false
//        self.lastPlayedDate = dict["lastPlayedDate"] as? String
//        self.currentStreak = dict["currentStreak"] as? Int ?? 0
//    }
//
//    var asDictionary: [String: Any] {
//        [
//            "playedToday": playedToday,
//            "solvedToday": solvedToday,
//            "lastPlayedDate": lastPlayedDate as Any,
//            "currentStreak": currentStreak
//        ]
//    }
//}
//
//struct DailyGameTracker: Codable {
//    var playedToday: Bool
//    var lastPlayedDate: String?
//    var currentStreak: Int
//
//    init(
//        playedToday: Bool = false,
//        lastPlayedDate: String? = nil,
//        currentStreak: Int = 0
//    ) {
//        self.playedToday = playedToday
//        self.lastPlayedDate = lastPlayedDate
//        self.currentStreak = currentStreak
//    }
//
//    init(dict: [String: Any]) {
//        self.playedToday = dict["playedToday"] as? Bool ?? false
//        self.lastPlayedDate = dict["lastPlayedDate"] as? String
//        self.currentStreak = dict["currentStreak"] as? Int ?? 0
//    }
//
//    var asDictionary: [String: Any] {
//        [
//            "playedToday": playedToday,
//            "lastPlayedDate": lastPlayedDate as Any,
//            "currentStreak": currentStreak
//        ]
//    }
//}


import Foundation
import FirebaseFirestore

struct UserProfile: Identifiable, Codable {
    let id: String
    let username: String
    let email: String

    // MARK: - Economy
    var coins: Int
    var totalCoinsEarned: Int
    var totalCoinsSpent: Int

    // MARK: - Collection
    var charactersCollected: [CollectedCharacter]
    var totalCharactersCollected: Int
    var favoriteCharacterID: String?
    var lastRewardUnlockedAt: Date?

    // MARK: - Scores / Progress
    var highScores: UserHighScores
    var gameProgress: UserGameProgress

    // MARK: - Social
    var friends: UserFriends

    // MARK: - Profile
    var currentCrewCharacterIDs: [String]
    var achievements: [UserAchievement]

    var createdAt: Date?

    init(
        id: String,
        username: String,
        email: String,
        coins: Int = 0,
        totalCoinsEarned: Int = 0,
        totalCoinsSpent: Int = 0,
        charactersCollected: [CollectedCharacter] = [],
        totalCharactersCollected: Int = 0,
        favoriteCharacterID: String? = nil,
        lastRewardUnlockedAt: Date? = nil,
        highScores: UserHighScores = UserHighScores(),
        gameProgress: UserGameProgress = UserGameProgress(),
        friends: UserFriends = UserFriends(),
        currentCrewCharacterIDs: [String] = [],
        achievements: [UserAchievement] = [],
        createdAt: Date? = nil
    ) {
        self.id = id
        self.username = username
        self.email = email
        self.coins = coins
        self.totalCoinsEarned = totalCoinsEarned
        self.totalCoinsSpent = totalCoinsSpent
        self.charactersCollected = charactersCollected
        self.totalCharactersCollected = totalCharactersCollected
        self.favoriteCharacterID = favoriteCharacterID
        self.lastRewardUnlockedAt = lastRewardUnlockedAt
        self.highScores = highScores
        self.gameProgress = gameProgress
        self.friends = friends
        self.currentCrewCharacterIDs = currentCrewCharacterIDs
        self.achievements = achievements
        self.createdAt = createdAt
    }

    init(id: String, data: [String: Any]) {
        self.id = id
        self.username = data["username"] as? String ?? ""
        self.email = data["email"] as? String ?? ""

        self.coins = data["coins"] as? Int ?? 0
        self.totalCoinsEarned = data["totalCoinsEarned"] as? Int ?? 0
        self.totalCoinsSpent = data["totalCoinsSpent"] as? Int ?? 0

        let rawCharacters = data["charactersCollected"] as? [[String: Any]] ?? []
        self.charactersCollected = rawCharacters.compactMap { CollectedCharacter(dict: $0) }

        self.totalCharactersCollected = data["totalCharactersCollected"] as? Int ?? self.charactersCollected.count
        self.favoriteCharacterID = data["favoriteCharacterID"] as? String

        if let timestamp = data["lastRewardUnlockedAt"] as? Timestamp {
            self.lastRewardUnlockedAt = timestamp.dateValue()
        } else {
            self.lastRewardUnlockedAt = nil
        }

        if let highScoreDict = data["highScores"] as? [String: Any] {
            self.highScores = UserHighScores(dict: highScoreDict)
        } else {
            self.highScores = UserHighScores()
        }

        if let progressDict = data["gameProgress"] as? [String: Any] {
            self.gameProgress = UserGameProgress(dict: progressDict)
        } else {
            self.gameProgress = UserGameProgress()
        }

        if let friendsDict = data["friends"] as? [String: Any] {
            self.friends = UserFriends(dict: friendsDict)
        } else {
            self.friends = UserFriends()
        }

        self.currentCrewCharacterIDs = data["currentCrewCharacterIDs"] as? [String] ?? []

        let rawAchievements = data["achievements"] as? [[String: Any]] ?? []
        self.achievements = rawAchievements.compactMap { UserAchievement(dict: $0) }

        if let timestamp = data["createdAt"] as? Timestamp {
            self.createdAt = timestamp.dateValue()
        } else {
            self.createdAt = nil
        }
    }

    var asDictionary: [String: Any] {
        [
            "username": username,
            "email": email,
            "coins": coins,
            "totalCoinsEarned": totalCoinsEarned,
            "totalCoinsSpent": totalCoinsSpent,
            "charactersCollected": charactersCollected.map { $0.asDictionary },
            "totalCharactersCollected": totalCharactersCollected,
            "favoriteCharacterID": favoriteCharacterID as Any,
            "lastRewardUnlockedAt": lastRewardUnlockedAt.map { Timestamp(date: $0) } as Any,
            "highScores": highScores.asDictionary,
            "gameProgress": gameProgress.asDictionary,
            "friends": friends.asDictionary,
            "currentCrewCharacterIDs": currentCrewCharacterIDs,
            "achievements": achievements.map { $0.asDictionary },
            "createdAt": createdAt.map { Timestamp(date: $0) } as Any
        ]
    }
}

// MARK: - Collected Character

struct CollectedCharacter: Identifiable, Codable {
    let id: String
    let name: String
    let collectedAt: Date?
    let infoURL: String
    let rarity: CharacterRarity
    let imageURL: String?

    init(
        id: String,
        name: String,
        collectedAt: Date? = nil,
        infoURL: String,
        rarity: CharacterRarity,
        imageURL: String? = nil
    ) {
        self.id = id
        self.name = name
        self.collectedAt = collectedAt
        self.infoURL = infoURL
        self.rarity = rarity
        self.imageURL = imageURL
    }

    init?(dict: [String: Any]) {
        guard let id = dict["id"] as? String,
              let name = dict["name"] as? String,
              let infoURL = dict["infoURL"] as? String,
              let rarityRaw = dict["rarity"] as? String,
              let rarity = CharacterRarity(rawValue: rarityRaw) else {
            return nil
        }

        self.id = id
        self.name = name
        self.infoURL = infoURL
        self.rarity = rarity
        self.imageURL = dict["imageURL"] as? String

        if let timestamp = dict["collectedAt"] as? Timestamp {
            self.collectedAt = timestamp.dateValue()
        } else {
            self.collectedAt = nil
        }
    }

    var asDictionary: [String: Any] {
        [
            "id": id,
            "name": name,
            "collectedAt": collectedAt.map { Timestamp(date: $0) } as Any,
            "infoURL": infoURL,
            "rarity": rarity.rawValue,
            "imageURL": imageURL as Any
        ]
    }
}

enum CharacterRarity: String, Codable, CaseIterable {
    case common
    case rare
    case epic
    case legendary
    case mythic
}

// MARK: - High Scores

struct UserHighScores: Codable {
    var bounty: ScoreSet
    var crew: ScoreSet

    init(
        bounty: ScoreSet = ScoreSet(),
        crew: ScoreSet = ScoreSet()
    ) {
        self.bounty = bounty
        self.crew = crew
    }

    init(dict: [String: Any]) {
        self.bounty = ScoreSet(dict: dict["bounty"] as? [String: Any] ?? [:])
        self.crew = ScoreSet(dict: dict["crew"] as? [String: Any] ?? [:])
    }

    var asDictionary: [String: Any] {
        [
            "bounty": bounty.asDictionary,
            "crew": crew.asDictionary
        ]
    }
}

struct ScoreSet: Codable {
    var daily: Int
    var weekly: Int
    var monthly: Int
    var allTime: Int

    init(daily: Int = 0, weekly: Int = 0, monthly: Int = 0, allTime: Int = 0) {
        self.daily = daily
        self.weekly = weekly
        self.monthly = monthly
        self.allTime = allTime
    }

    init(dict: [String: Any]) {
        self.daily = dict["daily"] as? Int ?? 0
        self.weekly = dict["weekly"] as? Int ?? 0
        self.monthly = dict["monthly"] as? Int ?? 0
        self.allTime = dict["allTime"] as? Int ?? 0
    }

    var asDictionary: [String: Any] {
        [
            "daily": daily,
            "weekly": weekly,
            "monthly": monthly,
            "allTime": allTime
        ]
    }
}

// MARK: - Game Progress

struct UserGameProgress: Codable {
    var connections: ConnectionsStats
    var bountyChallenge: DailyGameTracker
    var bountyOrder: BountyOrderStats
    var trivia: TriviaStats
    var crewChallenge: DailyGameTracker

    init(
        connections: ConnectionsStats = ConnectionsStats(),
        bountyChallenge: DailyGameTracker = DailyGameTracker(),
        bountyOrder: BountyOrderStats = BountyOrderStats(),
        trivia: TriviaStats = TriviaStats(),
        crewChallenge: DailyGameTracker = DailyGameTracker()
    ) {
        self.connections = connections
        self.bountyChallenge = bountyChallenge
        self.bountyOrder = bountyOrder
        self.trivia = trivia
        self.crewChallenge = crewChallenge
    }

    init(dict: [String: Any]) {
        self.connections = ConnectionsStats(dict: dict["connections"] as? [String: Any] ?? [:])
        self.bountyChallenge = DailyGameTracker(dict: dict["bountyChallenge"] as? [String: Any] ?? [:])
        self.bountyOrder = BountyOrderStats(dict: dict["bountyOrder"] as? [String: Any] ?? [:])
        self.trivia = TriviaStats(dict: dict["trivia"] as? [String: Any] ?? [:])
        self.crewChallenge = DailyGameTracker(dict: dict["crewChallenge"] as? [String: Any] ?? [:])
    }

    var asDictionary: [String: Any] {
        [
            "connections": connections.asDictionary,
            "bountyChallenge": bountyChallenge.asDictionary,
            "bountyOrder": bountyOrder.asDictionary,
            "trivia": trivia.asDictionary,
            "crewChallenge": crewChallenge.asDictionary
        ]
    }
}

struct ConnectionsStats: Codable {
    var playedToday: Bool
    var solvedToday: Bool
    var lastPlayedDate: String?
    var currentStreak: Int
    var totalPlayed: Int

    var perfectCount: Int
    var oneTryCount: Int
    var twoTryCount: Int
    var threeTryCount: Int
    var failedCount: Int

    init(
        playedToday: Bool = false,
        solvedToday: Bool = false,
        lastPlayedDate: String? = nil,
        currentStreak: Int = 0,
        totalPlayed: Int = 0,
        perfectCount: Int = 0,
        oneTryCount: Int = 0,
        twoTryCount: Int = 0,
        threeTryCount: Int = 0,
        failedCount: Int = 0
    ) {
        self.playedToday = playedToday
        self.solvedToday = solvedToday
        self.lastPlayedDate = lastPlayedDate
        self.currentStreak = currentStreak
        self.totalPlayed = totalPlayed
        self.perfectCount = perfectCount
        self.oneTryCount = oneTryCount
        self.twoTryCount = twoTryCount
        self.threeTryCount = threeTryCount
        self.failedCount = failedCount
    }

    init(dict: [String: Any]) {
        self.playedToday = dict["playedToday"] as? Bool ?? false
        self.solvedToday = dict["solvedToday"] as? Bool ?? false
        self.lastPlayedDate = dict["lastPlayedDate"] as? String
        self.currentStreak = dict["currentStreak"] as? Int ?? 0
        self.totalPlayed = dict["totalPlayed"] as? Int ?? 0

        self.perfectCount = dict["perfectCount"] as? Int ?? 0
        self.oneTryCount = dict["oneTryCount"] as? Int ?? 0
        self.twoTryCount = dict["twoTryCount"] as? Int ?? 0
        self.threeTryCount = dict["threeTryCount"] as? Int ?? 0
        self.failedCount = dict["failedCount"] as? Int ?? 0
    }

    var asDictionary: [String: Any] {
        [
            "playedToday": playedToday,
            "solvedToday": solvedToday,
            "lastPlayedDate": lastPlayedDate as Any,
            "currentStreak": currentStreak,
            "totalPlayed": totalPlayed,
            "perfectCount": perfectCount,
            "oneTryCount": oneTryCount,
            "twoTryCount": twoTryCount,
            "threeTryCount": threeTryCount,
            "failedCount": failedCount
        ]
    }
}

struct DailyGameTracker: Codable {
    var playedToday: Bool
    var lastPlayedDate: String?
    var currentStreak: Int
    var totalPlayed: Int

    init(
        playedToday: Bool = false,
        lastPlayedDate: String? = nil,
        currentStreak: Int = 0,
        totalPlayed: Int = 0
    ) {
        self.playedToday = playedToday
        self.lastPlayedDate = lastPlayedDate
        self.currentStreak = currentStreak
        self.totalPlayed = totalPlayed
    }

    init(dict: [String: Any]) {
        self.playedToday = dict["playedToday"] as? Bool ?? false
        self.lastPlayedDate = dict["lastPlayedDate"] as? String
        self.currentStreak = dict["currentStreak"] as? Int ?? 0
        self.totalPlayed = dict["totalPlayed"] as? Int ?? 0
    }

    var asDictionary: [String: Any] {
        [
            "playedToday": playedToday,
            "lastPlayedDate": lastPlayedDate as Any,
            "currentStreak": currentStreak,
            "totalPlayed": totalPlayed
        ]
    }
}

struct BountyOrderStats: Codable {
    var playedToday: Bool
    var lastPlayedDate: String?
    var currentStreak: Int
    var totalPlayed: Int

    var perfectOrderCount: Int

    init(
        playedToday: Bool = false,
        lastPlayedDate: String? = nil,
        currentStreak: Int = 0,
        totalPlayed: Int = 0,
        perfectOrderCount: Int = 0
    ) {
        self.playedToday = playedToday
        self.lastPlayedDate = lastPlayedDate
        self.currentStreak = currentStreak
        self.totalPlayed = totalPlayed
        self.perfectOrderCount = perfectOrderCount
    }

    init(dict: [String: Any]) {
        self.playedToday = dict["playedToday"] as? Bool ?? false
        self.lastPlayedDate = dict["lastPlayedDate"] as? String
        self.currentStreak = dict["currentStreak"] as? Int ?? 0
        self.totalPlayed = dict["totalPlayed"] as? Int ?? 0
        self.perfectOrderCount = dict["perfectOrderCount"] as? Int ?? 0
    }

    var asDictionary: [String: Any] {
        [
            "playedToday": playedToday,
            "lastPlayedDate": lastPlayedDate as Any,
            "currentStreak": currentStreak,
            "totalPlayed": totalPlayed,
            "perfectOrderCount": perfectOrderCount
        ]
    }
}

struct TriviaStats: Codable {
    var playedToday: Bool
    var lastPlayedDate: String?
    var currentStreak: Int
    var totalPlayed: Int

    var tenOutOfTenCount: Int
    var nineOutOfTenCount: Int
    var eightOutOfTenCount: Int
    var sevenOutOfTenCount: Int
    var sixOutOfTenCount: Int
    var fiveOutOfTenCount: Int
    var fourOutOfTenCount: Int
    var threeOutOfTenCount: Int
    var twoOutOfTenCount: Int
    var oneOutOfTenCount: Int
    var zeroOutOfTenCount: Int

    init(
        playedToday: Bool = false,
        lastPlayedDate: String? = nil,
        currentStreak: Int = 0,
        totalPlayed: Int = 0,
        tenOutOfTenCount: Int = 0,
        nineOutOfTenCount: Int = 0,
        eightOutOfTenCount: Int = 0,
        sevenOutOfTenCount: Int = 0,
        sixOutOfTenCount: Int = 0,
        fiveOutOfTenCount: Int = 0,
        fourOutOfTenCount: Int = 0,
        threeOutOfTenCount: Int = 0,
        twoOutOfTenCount: Int = 0,
        oneOutOfTenCount: Int = 0,
        zeroOutOfTenCount: Int = 0
    ) {
        self.playedToday = playedToday
        self.lastPlayedDate = lastPlayedDate
        self.currentStreak = currentStreak
        self.totalPlayed = totalPlayed
        self.tenOutOfTenCount = tenOutOfTenCount
        self.nineOutOfTenCount = nineOutOfTenCount
        self.eightOutOfTenCount = eightOutOfTenCount
        self.sevenOutOfTenCount = sevenOutOfTenCount
        self.sixOutOfTenCount = sixOutOfTenCount
        self.fiveOutOfTenCount = fiveOutOfTenCount
        self.fourOutOfTenCount = fourOutOfTenCount
        self.threeOutOfTenCount = threeOutOfTenCount
        self.twoOutOfTenCount = twoOutOfTenCount
        self.oneOutOfTenCount = oneOutOfTenCount
        self.zeroOutOfTenCount = zeroOutOfTenCount
    }

    init(dict: [String: Any]) {
        self.playedToday = dict["playedToday"] as? Bool ?? false
        self.lastPlayedDate = dict["lastPlayedDate"] as? String
        self.currentStreak = dict["currentStreak"] as? Int ?? 0
        self.totalPlayed = dict["totalPlayed"] as? Int ?? 0

        self.tenOutOfTenCount = dict["tenOutOfTenCount"] as? Int ?? 0
        self.nineOutOfTenCount = dict["nineOutOfTenCount"] as? Int ?? 0
        self.eightOutOfTenCount = dict["eightOutOfTenCount"] as? Int ?? 0
        self.sevenOutOfTenCount = dict["sevenOutOfTenCount"] as? Int ?? 0
        self.sixOutOfTenCount = dict["sixOutOfTenCount"] as? Int ?? 0
        self.fiveOutOfTenCount = dict["fiveOutOfTenCount"] as? Int ?? 0
        self.fourOutOfTenCount = dict["fourOutOfTenCount"] as? Int ?? 0
        self.threeOutOfTenCount = dict["threeOutOfTenCount"] as? Int ?? 0
        self.twoOutOfTenCount = dict["twoOutOfTenCount"] as? Int ?? 0
        self.oneOutOfTenCount = dict["oneOutOfTenCount"] as? Int ?? 0
        self.zeroOutOfTenCount = dict["zeroOutOfTenCount"] as? Int ?? 0
    }

    var asDictionary: [String: Any] {
        [
            "playedToday": playedToday,
            "lastPlayedDate": lastPlayedDate as Any,
            "currentStreak": currentStreak,
            "totalPlayed": totalPlayed,
            "tenOutOfTenCount": tenOutOfTenCount,
            "nineOutOfTenCount": nineOutOfTenCount,
            "eightOutOfTenCount": eightOutOfTenCount,
            "sevenOutOfTenCount": sevenOutOfTenCount,
            "sixOutOfTenCount": sixOutOfTenCount,
            "fiveOutOfTenCount": fiveOutOfTenCount,
            "fourOutOfTenCount": fourOutOfTenCount,
            "threeOutOfTenCount": threeOutOfTenCount,
            "twoOutOfTenCount": twoOutOfTenCount,
            "oneOutOfTenCount": oneOutOfTenCount,
            "zeroOutOfTenCount": zeroOutOfTenCount
        ]
    }
}

// MARK: - Friends

struct UserFriends: Codable {
    var accepted: [String]
    var sent: [String]
    var received: [String]

    init(
        accepted: [String] = [],
        sent: [String] = [],
        received: [String] = []
    ) {
        self.accepted = accepted
        self.sent = sent
        self.received = received
    }

    init(dict: [String: Any]) {
        self.accepted = dict["accepted"] as? [String] ?? []
        self.sent = dict["sent"] as? [String] ?? []
        self.received = dict["received"] as? [String] ?? []
    }

    var asDictionary: [String: Any] {
        [
            "accepted": accepted,
            "sent": sent,
            "received": received
        ]
    }
}

// MARK: - Achievements

struct UserAchievement: Identifiable, Codable {
    let id: String
    let title: String
    let description: String
    let unlocked: Bool
    let unlockedAt: Date?

    init(
        id: String,
        title: String,
        description: String,
        unlocked: Bool = false,
        unlockedAt: Date? = nil
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.unlocked = unlocked
        self.unlockedAt = unlockedAt
    }

    init?(dict: [String: Any]) {
        guard let id = dict["id"] as? String,
              let title = dict["title"] as? String,
              let description = dict["description"] as? String else {
            return nil
        }

        self.id = id
        self.title = title
        self.description = description
        self.unlocked = dict["unlocked"] as? Bool ?? false

        if let timestamp = dict["unlockedAt"] as? Timestamp {
            self.unlockedAt = timestamp.dateValue()
        } else {
            self.unlockedAt = nil
        }
    }

    var asDictionary: [String: Any] {
        [
            "id": id,
            "title": title,
            "description": description,
            "unlocked": unlocked,
            "unlockedAt": unlockedAt.map { Timestamp(date: $0) } as Any
        ]
    }
}




