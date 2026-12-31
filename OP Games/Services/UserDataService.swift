//
//  UserDataService.swift
//  OP Games
//
//  Created by Diego Balbi on 3/21/26.
//


import Foundation
import FirebaseAuth
import FirebaseFirestore

@MainActor
final class UserDataService {
    static let shared = UserDataService()

    private let db = Firestore.firestore()
    private let auth = Auth.auth()

    private init() {}

    // MARK: - Current User

    func fetchCurrentUserProfile() async throws -> UserProfile {
        guard let uid = auth.currentUser?.uid else {
            throw NSError(domain: "Auth", code: 0, userInfo: [NSLocalizedDescriptionKey: "No logged in user."])
        }

        let doc = try await db.collection("users").document(uid).getDocument()

        guard let data = doc.data() else {
            throw NSError(domain: "Firestore", code: 0, userInfo: [NSLocalizedDescriptionKey: "Profile not found."])
        }

        return UserProfile(id: doc.documentID, data: data)
    }

    // MARK: - Fetch Another User

    func fetchUserProfile(username: String) async throws -> UserProfile {
        let snapshot = try await db.collection("users")
            .whereField("username", isEqualTo: username)
            .limit(to: 1)
            .getDocuments()

        guard let doc = snapshot.documents.first else {
            throw NSError(domain: "Firestore", code: 0, userInfo: [NSLocalizedDescriptionKey: "User not found."])
        }

        return UserProfile(id: doc.documentID, data: doc.data())
    }

    // MARK: - Friends

    func sendFriendRequest(to targetUsername: String) async throws {
        let currentUser = try await fetchCurrentUserProfile()
        let cleanTarget = targetUsername.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !cleanTarget.isEmpty else {
            throw NSError(domain: "Friends", code: 0, userInfo: [NSLocalizedDescriptionKey: "Enter a username."])
        }

        guard cleanTarget != currentUser.username else {
            throw NSError(domain: "Friends", code: 0, userInfo: [NSLocalizedDescriptionKey: "You can’t add yourself."])
        }

        guard !currentUser.friends.accepted.contains(cleanTarget),
              !currentUser.friends.sent.contains(cleanTarget) else {
            throw NSError(domain: "Friends", code: 0, userInfo: [NSLocalizedDescriptionKey: "Invalid or duplicate request."])
        }

        let targetUser = try await fetchUserProfile(username: cleanTarget)

        let currentRef = db.collection("users").document(currentUser.id)
        let targetRef = db.collection("users").document(targetUser.id)

        let batch = db.batch()
        batch.updateData([
            "friends.sent": FieldValue.arrayUnion([cleanTarget])
        ], forDocument: currentRef)

        batch.updateData([
            "friends.received": FieldValue.arrayUnion([currentUser.username])
        ], forDocument: targetRef)

        try await batch.commit()
    }

    func acceptFriendRequest(from username: String) async throws {
        let currentUser = try await fetchCurrentUserProfile()
        let targetUser = try await fetchUserProfile(username: username)

        let currentRef = db.collection("users").document(currentUser.id)
        let targetRef = db.collection("users").document(targetUser.id)

        let batch = db.batch()

        batch.updateData([
            "friends.received": FieldValue.arrayRemove([username]),
            "friends.accepted": FieldValue.arrayUnion([username])
        ], forDocument: currentRef)

        batch.updateData([
            "friends.sent": FieldValue.arrayRemove([currentUser.username]),
            "friends.accepted": FieldValue.arrayUnion([currentUser.username])
        ], forDocument: targetRef)

        try await batch.commit()
    }

    func rejectFriendRequest(from username: String) async throws {
        let currentUser = try await fetchCurrentUserProfile()
        let targetUser = try await fetchUserProfile(username: username)

        let currentRef = db.collection("users").document(currentUser.id)
        let targetRef = db.collection("users").document(targetUser.id)

        let batch = db.batch()

        batch.updateData([
            "friends.received": FieldValue.arrayRemove([username])
        ], forDocument: currentRef)

        batch.updateData([
            "friends.sent": FieldValue.arrayRemove([currentUser.username])
        ], forDocument: targetRef)

        try await batch.commit()
    }

    func cancelSentRequest(to username: String) async throws {
        let currentUser = try await fetchCurrentUserProfile()
        let targetUser = try await fetchUserProfile(username: username)

        let currentRef = db.collection("users").document(currentUser.id)
        let targetRef = db.collection("users").document(targetUser.id)

        let batch = db.batch()

        batch.updateData([
            "friends.sent": FieldValue.arrayRemove([username])
        ], forDocument: currentRef)

        batch.updateData([
            "friends.received": FieldValue.arrayRemove([currentUser.username])
        ], forDocument: targetRef)

        try await batch.commit()
    }

    func removeFriend(username: String) async throws {
        let currentUser = try await fetchCurrentUserProfile()
        let targetUser = try await fetchUserProfile(username: username)

        let currentRef = db.collection("users").document(currentUser.id)
        let targetRef = db.collection("users").document(targetUser.id)

        let batch = db.batch()

        batch.updateData([
            "friends.accepted": FieldValue.arrayRemove([username])
        ], forDocument: currentRef)

        batch.updateData([
            "friends.accepted": FieldValue.arrayRemove([currentUser.username])
        ], forDocument: targetRef)

        try await batch.commit()
    }
}