//
//  AboutYouViewModel.swift
//  FER
//
//  Created by MAC on 26/11/26.
//

import Foundation
import Observation

@Observable
class AboutYouViewModel {
    private static let profileKey = "perfil"
    private static let levelKey = "nivel"
    private static let noticesKey = "avisos"
    private static let defaultNotices: Set<NoticeTopic> = [.convocatorias, .renovacion, .eventosSociales, .anuncios]

    private(set) var welcomeCompleted: Bool
    private(set) var profile: ScholarshipProfile
    private(set) var level: EducationLevel
    private(set) var notices: Set<NoticeTopic>

    init() {
        let storedProfile = UserDefaults.standard.string(forKey: Self.profileKey)
        let storedLevel = UserDefaults.standard.string(forKey: Self.levelKey)

        welcomeCompleted = storedProfile != nil
        profile = ScholarshipProfile.allCases.first { $0.slug == storedProfile } ?? .becado
        level = EducationLevel.allCases.first { $0.slug == storedLevel } ?? .universidad
        notices = Self.storedNotices()
    }

    func saveWelcome(profile: ScholarshipProfile, level: EducationLevel) {
        self.profile = profile
        self.level = level
        UserDefaults.standard.set(profile.slug, forKey: Self.profileKey)
        UserDefaults.standard.set(level.slug, forKey: Self.levelKey)
        welcomeCompleted = true
    }

    func onProfileSelected(_ profile: ScholarshipProfile) {
        self.profile = profile
        if welcomeCompleted {
            UserDefaults.standard.set(profile.slug, forKey: Self.profileKey)
        }
    }

    func onLevelSelected(_ level: EducationLevel) {
        self.level = level
        if welcomeCompleted {
            UserDefaults.standard.set(level.slug, forKey: Self.levelKey)
        }
    }

    func isNoticeOn(_ topic: NoticeTopic) -> Bool {
        notices.contains(topic)
    }

    func toggleNotice(_ topic: NoticeTopic) {
        var updated = notices
        if updated.contains(topic) {
            updated.remove(topic)
        } else {
            updated.insert(topic)
        }
        notices = updated
        UserDefaults.standard.set(updated.map(\.slug), forKey: Self.noticesKey)
    }

    func reset() {
        profile = .aspirante
        level = .universidad
        notices = Self.defaultNotices
        welcomeCompleted = false
        UserDefaults.standard.removeObject(forKey: Self.profileKey)
        UserDefaults.standard.removeObject(forKey: Self.levelKey)
        UserDefaults.standard.removeObject(forKey: Self.noticesKey)
    }

    private static func storedNotices() -> Set<NoticeTopic> {
        guard let stored = UserDefaults.standard.array(forKey: noticesKey) as? [String] else {
            return defaultNotices
        }
        return Set(NoticeTopic.allCases.filter { stored.contains($0.slug) })
    }
}
