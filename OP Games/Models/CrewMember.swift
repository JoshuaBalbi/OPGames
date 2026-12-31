//
//  CrewMember.swift
//  OP Games
//
//  Created by Diego Balbi on 3/20/26.
//


import Foundation

struct CrewMember: Codable, Identifiable, Equatable {
    let id = UUID()
    let name: String
    let rank: Int?
    let days: Int

    enum CodingKeys: String, CodingKey {
        case name
        case rank
        case days
    }

    static func == (lhs: CrewMember, rhs: CrewMember) -> Bool {
        lhs.name == rhs.name && lhs.days == rhs.days && lhs.rank == rhs.rank
    }

    var imageFileName: String {
        name
            .lowercased()
            .replacingOccurrences(of: "[\\s'.,-]", with: "_", options: .regularExpression)
            .replacingOccurrences(of: "_+", with: "_", options: .regularExpression)
            .replacingOccurrences(of: "[^a-z0-9_]", with: "", options: .regularExpression)
            .replacingOccurrences(of: "^_", with: "", options: .regularExpression)
    }
}