//
//  LocalStateStore.swift
//  FER
//
//  Created by MAC on 29/11/26.
//

import Foundation

struct LocalStateStore {
    static let likedPosts = "liked_posts"
    static let likedEvents = "liked_events"
    static let interestedEvents = "interested_events"

    func getIds(_ key: String) -> Set<Int> {
        Set(UserDefaults.standard.array(forKey: key) as? [Int] ?? [])
    }

    func saveIds(_ key: String, _ ids: Set<Int>) {
        UserDefaults.standard.set(Array(ids), forKey: key)
    }
}
