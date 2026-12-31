//
//  AuthViewModel.swift
//  OP Games
//
//  Created by Joshua Balbi on 3/19/26.


//import Foundation
//import FirebaseAuth
//import FirebaseFirestore
//
//@MainActor
//final class AuthViewModel: ObservableObject {
//    @Published var user: UserProfile?
//    @Published var isLoggedIn = false
//    @Published var errorMessage = ""
//    @Published var isLoading = false
//
//    private let auth = Auth.auth()
//    private let db = Firestore.firestore()
//    private var authStateHandle: AuthStateDidChangeListenerHandle?
//
//    init() {
//        listenToAuthState()
//    }
//
//    deinit {
//        if let handle = authStateHandle {
//            auth.removeStateDidChangeListener(handle)
//        }
//    }
//
//    // MARK: - Auth State Listener
//
//    func listenToAuthState() {
//        if let handle = authStateHandle {
//            auth.removeStateDidChangeListener(handle)
//        }
//
//        authStateHandle = auth.addStateDidChangeListener { [weak self] _, firebaseUser in
//            guard let self else { return }
//
//            Task {
//                if let firebaseUser {
//                    await self.fetchUserProfile(uid: firebaseUser.uid)
//                } else {
//                    self.user = nil
//                    self.isLoggedIn = false
//                }
//            }
//        }
//    }
//
//    // MARK: - Sign Up
//
//    func signUp(email: String, password: String, confirmPassword: String, username: String) async {
//        errorMessage = ""
//
//        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
//        let cleanUsername = username.trimmingCharacters(in: .whitespacesAndNewlines)
//        let usernameKey = cleanUsername.lowercased()
//
//        guard validateSignUp(
//            email: cleanEmail,
//            password: password,
//            confirmPassword: confirmPassword,
//            username: cleanUsername
//        ) else {
//            return
//        }
//
//        isLoading = true
//        defer { isLoading = false }
//
//        do {
//            let usernameRef = db.collection("usernames").document(usernameKey)
//            let usernameDoc = try await usernameRef.getDocument()
//
//            if usernameDoc.exists {
//                errorMessage = "That username is already taken."
//                return
//            }
//
//            let result = try await auth.createUser(withEmail: cleanEmail, password: password)
//            let uid = result.user.uid
//
//            let defaultProfile = UserProfile(
//                id: uid,
//                username: cleanUsername,
//                email: cleanEmail,
//                charactersCollected: [],
//                totalCharactersCollected: 0,
//                favoriteCharacterID: nil,
//                lastRewardUnlockedAt: nil,
//                highScores: UserHighScores(),
//                gameProgress: UserGameProgress(),
//                friendIDs: [],
//                createdAt: Date()
//            )
//
//            let batch = db.batch()
//
//            let userRef = db.collection("users").document(uid)
//            batch.setData(defaultProfile.asDictionary, forDocument: userRef)
//
//            batch.setData(
//                [
//                    "uid": uid,
//                    "username": cleanUsername,
//                    "createdAt": Timestamp(date: Date())
//                ],
//                forDocument: usernameRef
//            )
//
//            try await batch.commit()
//
//            await fetchUserProfile(uid: uid)
//        } catch {
//            errorMessage = friendlyFirebaseError(error)
//        }
//    }
//
//    // MARK: - Login
//
//    func login(email: String, password: String) async {
//        errorMessage = ""
//
//        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
//
//        guard !cleanEmail.isEmpty, !password.isEmpty else {
//            errorMessage = "Please enter both email and password."
//            return
//        }
//
//        isLoading = true
//        defer { isLoading = false }
//
//        do {
//            let result = try await auth.signIn(withEmail: cleanEmail, password: password)
//            await fetchUserProfile(uid: result.user.uid)
//        } catch {
//            errorMessage = friendlyFirebaseError(error)
//        }
//    }
//
//    // MARK: - Forgot Password
//
//    func sendPasswordReset(email: String) async -> Bool {
//        errorMessage = ""
//
//        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
//
//        guard !cleanEmail.isEmpty else {
//            errorMessage = "Enter your email first."
//            return false
//        }
//
//        isLoading = true
//        defer { isLoading = false }
//
//        do {
//            try await auth.sendPasswordReset(withEmail: cleanEmail)
//            return true
//        } catch {
//            errorMessage = friendlyFirebaseError(error)
//            return false
//        }
//    }
//
//    // MARK: - Logout
//
//    func logout() {
//        do {
//            try auth.signOut()
//            user = nil
//            isLoggedIn = false
//            errorMessage = ""
//        } catch {
//            errorMessage = friendlyFirebaseError(error)
//        }
//    }
//
//    // MARK: - Fetch User Profile
//
//    func fetchUserProfile(uid: String) async {
//        do {
//            let doc = try await db.collection("users").document(uid).getDocument()
//
//            guard let data = doc.data() else {
//                errorMessage = "Could not find your user profile."
//                user = nil
//                isLoggedIn = false
//                return
//            }
//
//            user = UserProfile(id: doc.documentID, data: data)
//            isLoggedIn = true
//        } catch {
//            errorMessage = "Failed to load profile: \(friendlyFirebaseError(error))"
//            user = nil
//            isLoggedIn = false
//        }
//    }
//
//    func reloadCurrentUser() async {
//        guard let uid = auth.currentUser?.uid else { return }
//        await fetchUserProfile(uid: uid)
//    }
//
//    // MARK: - Username Availability
//
//    func isUsernameAvailable(_ username: String) async -> Bool {
//        let cleanUsername = username.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
//
//        guard !cleanUsername.isEmpty else { return false }
//
//        do {
//            let doc = try await db.collection("usernames").document(cleanUsername).getDocument()
//            return !doc.exists
//        } catch {
//            return false
//        }
//    }
//
//    // MARK: - Validation
//
//    private func validateSignUp(email: String, password: String, confirmPassword: String, username: String) -> Bool {
//        if email.isEmpty || password.isEmpty || confirmPassword.isEmpty || username.isEmpty {
//            errorMessage = "Please fill in all fields."
//            return false
//        }
//
//        if !email.contains("@") || !email.contains(".") {
//            errorMessage = "Please enter a valid email address."
//            return false
//        }
//
//        if username.count < 3 {
//            errorMessage = "Username must be at least 3 characters."
//            return false
//        }
//
//        if username.count > 20 {
//            errorMessage = "Username must be 20 characters or fewer."
//            return false
//        }
//
//        let allowed = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: "_"))
//        if username.rangeOfCharacter(from: allowed.inverted) != nil {
//            errorMessage = "Username can only contain letters, numbers, and underscores."
//            return false
//        }
//
//        if password.count < 6 {
//            errorMessage = "Password must be at least 6 characters."
//            return false
//        }
//
//        if password != confirmPassword {
//            errorMessage = "Passwords do not match."
//            return false
//        }
//
//        return true
//    }
//
//    // MARK: - Friendly Firebase Errors
//
//    private func friendlyFirebaseError(_ error: Error) -> String {
//        let nsError = error as NSError
//
//        guard let code = AuthErrorCode(rawValue: nsError.code) else {
//            return error.localizedDescription
//        }
//
//        switch code {
//        case .emailAlreadyInUse:
//            return "That email is already in use."
//        case .invalidEmail:
//            return "That email address is invalid."
//        case .wrongPassword:
//            return "Incorrect password."
//        case .userNotFound:
//            return "No account was found for that email."
//        case .networkError:
//            return "Network error. Please try again."
//        case .weakPassword:
//            return "Password is too weak."
//        case .tooManyRequests:
//            return "Too many attempts. Please try again later."
//        default:
//            return error.localizedDescription
//        }
//    }
//}
//
//
//

import Foundation
import FirebaseAuth
import FirebaseFirestore

@MainActor
final class AuthViewModel: ObservableObject {
    @Published var user: UserProfile?
    @Published var isLoggedIn = false
    @Published var errorMessage = ""
    @Published var isLoading = false

    private let auth = Auth.auth()
    private let db = Firestore.firestore()
    private var authStateHandle: AuthStateDidChangeListenerHandle?

    init() {
        listenToAuthState()
    }

    deinit {
        if let handle = authStateHandle {
            auth.removeStateDidChangeListener(handle)
        }
    }

    // MARK: - Auth State Listener

    func listenToAuthState() {
        if let handle = authStateHandle {
            auth.removeStateDidChangeListener(handle)
        }

        authStateHandle = auth.addStateDidChangeListener { [weak self] _, firebaseUser in
            guard let self else { return }

            Task {
                if let firebaseUser {
                    await self.fetchUserProfile(uid: firebaseUser.uid)
                } else {
                    self.user = nil
                    self.isLoggedIn = false
                }
            }
        }
    }

    // MARK: - Sign Up

    func signUp(email: String, password: String, confirmPassword: String, username: String) async {
        errorMessage = ""

        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let cleanUsername = username.trimmingCharacters(in: .whitespacesAndNewlines)
        let usernameKey = cleanUsername.lowercased()

        guard validateSignUp(
            email: cleanEmail,
            password: password,
            confirmPassword: confirmPassword,
            username: cleanUsername
        ) else {
            return
        }

        isLoading = true
        defer { isLoading = false }

        do {
            let usernameRef = db.collection("usernames").document(usernameKey)
            let usernameDoc = try await usernameRef.getDocument()

            if usernameDoc.exists {
                errorMessage = "That username is already taken."
                return
            }

            let result = try await auth.createUser(withEmail: cleanEmail, password: password)
            let uid = result.user.uid

            let defaultProfile = UserProfile(
                id: uid,
                username: cleanUsername,
                email: cleanEmail,
                coins: 0,
                totalCoinsEarned: 0,
                totalCoinsSpent: 0,
                charactersCollected: [],
                totalCharactersCollected: 0,
                favoriteCharacterID: nil,
                lastRewardUnlockedAt: nil,
                highScores: UserHighScores(),
                gameProgress: UserGameProgress(),
                friends: UserFriends(),
                currentCrewCharacterIDs: [],
                achievements: [],
                createdAt: Date()
            )

            let batch = db.batch()

            let userRef = db.collection("users").document(uid)
            batch.setData(defaultProfile.asDictionary, forDocument: userRef)

            batch.setData(
                [
                    "uid": uid,
                    "username": cleanUsername,
                    "createdAt": Timestamp(date: Date())
                ],
                forDocument: usernameRef
            )

            try await batch.commit()

            await fetchUserProfile(uid: uid)
        } catch {
            errorMessage = friendlyFirebaseError(error)
        }
    }

    // MARK: - Login

    func login(email: String, password: String) async {
        errorMessage = ""

        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        guard !cleanEmail.isEmpty, !password.isEmpty else {
            errorMessage = "Please enter both email and password."
            return
        }

        isLoading = true
        defer { isLoading = false }

        do {
            let result = try await auth.signIn(withEmail: cleanEmail, password: password)
            await fetchUserProfile(uid: result.user.uid)
        } catch {
            errorMessage = friendlyFirebaseError(error)
        }
    }

    // MARK: - Forgot Password

    func sendPasswordReset(email: String) async -> Bool {
        errorMessage = ""

        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        guard !cleanEmail.isEmpty else {
            errorMessage = "Enter your email first."
            return false
        }

        isLoading = true
        defer { isLoading = false }

        do {
            try await auth.sendPasswordReset(withEmail: cleanEmail)
            return true
        } catch {
            errorMessage = friendlyFirebaseError(error)
            return false
        }
    }

    // MARK: - Logout

    func logout() {
        do {
            try auth.signOut()
            user = nil
            isLoggedIn = false
            errorMessage = ""
        } catch {
            errorMessage = friendlyFirebaseError(error)
        }
    }

    // MARK: - Fetch User Profile

    func fetchUserProfile(uid: String) async {
        do {
            let doc = try await db.collection("users").document(uid).getDocument()

            guard let data = doc.data() else {
                errorMessage = "Could not find your user profile."
                user = nil
                isLoggedIn = false
                return
            }

            user = UserProfile(id: doc.documentID, data: data)
            isLoggedIn = true
        } catch {
            errorMessage = "Failed to load profile: \(friendlyFirebaseError(error))"
            user = nil
            isLoggedIn = false
        }
    }

    func reloadCurrentUser() async {
        guard let uid = auth.currentUser?.uid else { return }
        await fetchUserProfile(uid: uid)
    }

    // MARK: - Username Availability

    func isUsernameAvailable(_ username: String) async -> Bool {
        let cleanUsername = username.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        guard !cleanUsername.isEmpty else { return false }

        do {
            let doc = try await db.collection("usernames").document(cleanUsername).getDocument()
            return !doc.exists
        } catch {
            return false
        }
    }

    // MARK: - Validation

    private func validateSignUp(email: String, password: String, confirmPassword: String, username: String) -> Bool {
        if email.isEmpty || password.isEmpty || confirmPassword.isEmpty || username.isEmpty {
            errorMessage = "Please fill in all fields."
            return false
        }

        if !email.contains("@") || !email.contains(".") {
            errorMessage = "Please enter a valid email address."
            return false
        }

        if username.count < 3 {
            errorMessage = "Username must be at least 3 characters."
            return false
        }

        if username.count > 20 {
            errorMessage = "Username must be 20 characters or fewer."
            return false
        }

        let allowed = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: "_"))
        if username.rangeOfCharacter(from: allowed.inverted) != nil {
            errorMessage = "Username can only contain letters, numbers, and underscores."
            return false
        }

        if password.count < 6 {
            errorMessage = "Password must be at least 6 characters."
            return false
        }

        if password != confirmPassword {
            errorMessage = "Passwords do not match."
            return false
        }

        return true
    }

    // MARK: - Friendly Firebase Errors

    private func friendlyFirebaseError(_ error: Error) -> String {
        let nsError = error as NSError

        guard let code = AuthErrorCode(rawValue: nsError.code) else {
            return error.localizedDescription
        }

        switch code {
        case .emailAlreadyInUse:
            return "That email is already in use."
        case .invalidEmail:
            return "That email address is invalid."
        case .wrongPassword:
            return "Incorrect password."
        case .userNotFound:
            return "No account was found for that email."
        case .networkError:
            return "Network error. Please try again."
        case .weakPassword:
            return "Password is too weak."
        case .tooManyRequests:
            return "Too many attempts. Please try again later."
        default:
            return error.localizedDescription
        }
    }
}
