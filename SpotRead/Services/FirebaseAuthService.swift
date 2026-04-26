import FirebaseAuth
import FirebaseCore
import GoogleSignIn
import UIKit

enum FirebaseAuthServiceError: LocalizedError {
    case missingClientID
    case missingPresentingController
    case missingIDToken

    var errorDescription: String? {
        switch self {
        case .missingClientID:
            return "找不到 Firebase Client ID。"
        case .missingPresentingController:
            return "目前無法開啟 Google 登入畫面。"
        case .missingIDToken:
            return "Google 登入失敗：缺少 ID Token。"
        }
    }
}

final class FirebaseAuthService {
    static let shared = FirebaseAuthService()

    private init() {}

    var currentUser: User? {
        Auth.auth().currentUser
    }

    func signIn(email: String, password: String) async throws -> User {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<User, Error>) in
            Auth.auth().signIn(withEmail: email, password: password) { result, error in
                if let error {
                    continuation.resume(throwing: error)
                    return
                }
                if let user = result?.user {
                    continuation.resume(returning: user)
                    return
                }
                continuation.resume(throwing: NSError(domain: "FirebaseAuthService", code: -1))
            }
        }
    }

    func register(displayName: String, email: String, password: String) async throws -> User {
        let user = try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<User, Error>) in
            Auth.auth().createUser(withEmail: email, password: password) { result, error in
                if let error {
                    continuation.resume(throwing: error)
                    return
                }
                if let user = result?.user {
                    continuation.resume(returning: user)
                    return
                }
                continuation.resume(throwing: NSError(domain: "FirebaseAuthService", code: -2))
            }
        }

        if !displayName.isEmpty {
            try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
                let request = user.createProfileChangeRequest()
                request.displayName = displayName
                request.commitChanges { error in
                    if let error {
                        continuation.resume(throwing: error)
                    } else {
                        continuation.resume(returning: ())
                    }
                }
            }
        }

        return Auth.auth().currentUser ?? user
    }

    func signInWithGoogle() async throws -> User {
        guard let clientID = FirebaseApp.app()?.options.clientID else {
            throw FirebaseAuthServiceError.missingClientID
        }
        guard let presentingController = topViewController() else {
            throw FirebaseAuthServiceError.missingPresentingController
        }

        GIDSignIn.sharedInstance.configuration = GIDConfiguration(clientID: clientID)
        let result = try await GIDSignIn.sharedInstance.signIn(withPresenting: presentingController)

        guard let idToken = result.user.idToken?.tokenString else {
            throw FirebaseAuthServiceError.missingIDToken
        }

        let credential = GoogleAuthProvider.credential(
            withIDToken: idToken,
            accessToken: result.user.accessToken.tokenString
        )

        return try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<User, Error>) in
            Auth.auth().signIn(with: credential) { authResult, error in
                if let error {
                    continuation.resume(throwing: error)
                    return
                }
                if let user = authResult?.user {
                    continuation.resume(returning: user)
                    return
                }
                continuation.resume(throwing: NSError(domain: "FirebaseAuthService", code: -3))
            }
        }
    }

    func handleOpenURL(_ url: URL) -> Bool {
        GIDSignIn.sharedInstance.handle(url)
    }

    func signOut() throws {
        GIDSignIn.sharedInstance.signOut()
        try Auth.auth().signOut()
    }

    private func topViewController(
        from base: UIViewController? = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
            .first(where: \.isKeyWindow)?
            .rootViewController
    ) -> UIViewController? {
        if let nav = base as? UINavigationController {
            return topViewController(from: nav.visibleViewController)
        }
        if let tab = base as? UITabBarController, let selected = tab.selectedViewController {
            return topViewController(from: selected)
        }
        if let presented = base?.presentedViewController {
            return topViewController(from: presented)
        }
        return base
    }
}
