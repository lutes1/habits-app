//
//  WidgetDeepLink.swift
//  Shared
//
//  Created by AI on 11.06.2026.
//

import Foundation

/// A deep link destination the app can open from one of its widgets.
///
/// Widgets attach the matching ``url`` via `.widgetURL(_:)`. When the app is
/// launched from a widget tap, the scene parses the incoming URL back into a
/// `WidgetDeepLink` and routes to the corresponding tab/page.
public enum WidgetDeepLink: Equatable, Sendable {
    /// Open the habits list page.
    case habitsList
    /// Open the challenges list page.
    case challengesList
    /// Open the details page for a specific habit.
    case habitDetails(id: UUID)
    /// Open the details page for a specific challenge.
    case challengeDetails(id: UUID)

    /// Custom URL scheme registered by the app for widget deep links.
    public static let scheme = "habiton"

    private enum _Host {
        static let habits = "habits"
        static let challenges = "challenges"
        static let habit = "habit"
        static let challenge = "challenge"
    }

    private static let _idQueryItem = "id"

    /// The URL representing this destination, e.g. `habiton://habit?id=<uuid>`.
    public var url: URL {
        var components = URLComponents()
        components.scheme = Self.scheme

        switch self {
        case .habitsList:
            components.host = _Host.habits
        case .challengesList:
            components.host = _Host.challenges
        case .habitDetails(let id):
            components.host = _Host.habit
            components.queryItems = [URLQueryItem(name: Self._idQueryItem, value: id.uuidString)]
        case .challengeDetails(let id):
            components.host = _Host.challenge
            components.queryItems = [URLQueryItem(name: Self._idQueryItem, value: id.uuidString)]
        }

        // A scheme + host always produces a valid URL.
        return components.url!
    }

    /// Parses an incoming widget URL, returning `nil` when it isn't a recognised deep link.
    public init?(url: URL) {
        guard let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
              components.scheme == Self.scheme else {
            return nil
        }

        let idValue = components.queryItems?.first(where: { $0.name == Self._idQueryItem })?.value

        switch components.host {
        case _Host.habits:
            self = .habitsList
        case _Host.challenges:
            self = .challengesList
        case _Host.habit:
            guard let idValue, let id = UUID(uuidString: idValue) else { return nil }
            self = .habitDetails(id: id)
        case _Host.challenge:
            guard let idValue, let id = UUID(uuidString: idValue) else { return nil }
            self = .challengeDetails(id: id)
        default:
            return nil
        }
    }

    /// Builds a habit deep link from a raw id string, falling back to the habits list
    /// when no valid habit is selected (e.g. the "all habits" calendar widget).
    public static func habit(idString: String?) -> WidgetDeepLink {
        if let idString, let id = UUID(uuidString: idString) {
            return .habitDetails(id: id)
        }
        return .habitsList
    }

    /// Builds a challenge deep link from a raw id string, falling back to the challenges
    /// list when no valid challenge is selected.
    public static func challenge(idString: String?) -> WidgetDeepLink {
        if let idString, let id = UUID(uuidString: idString) {
            return .challengeDetails(id: id)
        }
        return .challengesList
    }
}
