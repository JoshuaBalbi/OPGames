//
//  BankService.swift
//  OP Games
//
//  Created by Diego Balbi on 3/25/26.
//


//
//  BankService.swift
//  OP Games
//

//
//  BankService.swift
//  OP Games
//

import Foundation
import FirebaseAuth
import FirebaseFirestore

@MainActor
final class BankService {
    static let shared = BankService()

    private let db = Firestore.firestore()

    private init() {}

    func addCoinToBank() async throws {
        guard let uid = Auth.auth().currentUser?.uid else {
            throw NSError(
                domain: "BankService",
                code: 401,
                userInfo: [NSLocalizedDescriptionKey: "No authenticated user found."]
            )
        }

        let userRef = db.collection("users").document(uid)

        try await userRef.setData([
            "coins": FieldValue.increment(Int64(1)),
            "totalCoinsEarned": FieldValue.increment(Int64(1))
        ], merge: true)
    }
}
