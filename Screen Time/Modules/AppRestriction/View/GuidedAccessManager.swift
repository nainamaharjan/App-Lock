import Foundation
import UIKit
import Combine

/// A convenience manager that wraps Guided Access APIs and publishes status changes.
///
/// Usage:
///   let manager = GuidedAccessManager.shared
///   manager.$isEnabled.sink { ... }
///   await manager.requestSession(enabled: true)
///   await manager.configure(features: [.voiceOver], enabled: false)
final class GuidedAccessManager: ObservableObject {
    // MARK: - Singleton
    static let shared = GuidedAccessManager()

    // MARK: - Published state
    /// Reflects `UIAccessibility.isGuidedAccessEnabled` and updates when the system posts
    /// `UIAccessibility.guidedAccessStatusDidChangeNotification`.
    @Published private(set) var isEnabled: Bool = UIAccessibility.isGuidedAccessEnabled

    // MARK: - Private
    private var cancellable: AnyCancellable?

    private init() {
        // Observe status changes and keep `isEnabled` in sync.
        cancellable = NotificationCenter.default
            .publisher(for: UIAccessibility.guidedAccessStatusDidChangeNotification)
            .sink { [weak self] _ in
                self?.isEnabled = UIAccessibility.isGuidedAccessEnabled
            }
    }

    // MARK: - Status
    /// Returns the current Guided Access enabled state.
    var currentStatus: Bool { UIAccessibility.isGuidedAccessEnabled }

    // MARK: - Session control
    /// Requests entering or exiting Guided Access Single App mode.
    /// - Parameters:
    ///   - enabled: Pass `true` to enter, `false` to exit.
    /// - Returns: `true` if the system accepted the request.
    @discardableResult
    func requestSession(enabled: Bool) async -> Bool {
        await withCheckedContinuation { continuation in
            UIAccessibility.requestGuidedAccessSession(enabled: enabled) { success in
                continuation.resume(returning: success)
            }
        }
    }

    // MARK: - Feature configuration
    /// Enables or disables specific Guided Access accessibility features for your app while in a session.
    /// - Parameters:
    ///   - features: The features to configure.
    ///   - enabled: Whether to enable or disable the features.
    /// - Returns: A tuple of the success flag and an optional error.
//    @discardableResult
//    func configure(features: UIAccessibility.GuidedAccessAccessibilityFeature,
//                   enabled: Bool) async -> (Bool, Error?) {
//        await withCheckedContinuation { continuation in
//            UIAccessibility.configureForGuidedAccess(features: features, enabled: enabled) { success, error in
//                continuation.resume(returning: (success, error))
//            }
//        }
//    }

    // MARK: - Restrictions
    /// Returns the restriction state for a given Guided Access restriction identifier.
    func restrictionState(for identifier: String) -> UIAccessibility.GuidedAccessRestrictionState {
        UIAccessibility.guidedAccessRestrictionState(forIdentifier: identifier)
    }
}

// MARK: - Convenience extensions
//extension UIAccessibility.GuidedAccessAccessibilityFeature: @unchecked Sendable {}
extension UIAccessibility.GuidedAccessRestrictionState: CustomStringConvertible {
    public var description: String {
        switch self {
        case .allow: return "allow"
        case .deny: return "deny"
        @unknown default: return "unknown"
        }
    }
}

/// A lightweight error wrapper around Guided Access operations, if you want to surface failures.
public struct GuidedAccessError: LocalizedError, Equatable {
    public enum Code: Equatable {
        case requestFailed
        case configurationFailed
        case restricted(identifier: String)
    }

    public let code: Code
    public let underlying: Error?

    public var errorDescription: String? {
        switch code {
        case .requestFailed:
            return "Guided Access session request failed."
        case .configurationFailed:
            return "Failed to configure Guided Access features."
        case .restricted(let identifier):
            return "Guided Access restriction active: \(identifier)."
        }
    }

    public init(code: Code, underlying: Error? = nil) {
        self.code = code
        self.underlying = underlying
    }
}
public extension GuidedAccessError {
    static func == (lhs: GuidedAccessError, rhs: GuidedAccessError) -> Bool {
        lhs.code == rhs.code && String(describing: lhs.underlying) == String(describing: rhs.underlying)
    }
}

