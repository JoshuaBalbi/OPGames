//
//  BountyCharacter.swift
//  OP Games
//
//  Created by Joshua Balbi on 3/19/26.
//


import Foundation

struct BountyCharacter: Codable, Identifiable, Equatable {
    let id = UUID()
    let name: String
    let bounty: Int

    enum CodingKeys: String, CodingKey {
        case name
        case bounty
    }

    static func == (lhs: BountyCharacter, rhs: BountyCharacter) -> Bool {
        lhs.name == rhs.name && lhs.bounty == rhs.bounty
    }

    var imageFileName: String {
        name
            .lowercased()
            .replacingOccurrences(of: "[\\s'.,-]", with: "_", options: .regularExpression)
            .replacingOccurrences(of: "_+", with: "_", options: .regularExpression)
            .replacingOccurrences(of: "[^a-z0-9_]", with: "", options: .regularExpression)
            .replacingOccurrences(of: "^_", with: "", options: .regularExpression)
            + ".png"
    }
}
