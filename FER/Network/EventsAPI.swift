//
//  EventsAPI.swift
//  FER
//
//  Created by MAC on 29/11/26.
//

import Foundation

struct EventsAPI {
    func getEvents() async throws -> StrapiListResponse<EventDto> {
        try await APIClient.shared.get("events", query: [
            URLQueryItem(name: "populate[photo]", value: "true"),
            URLQueryItem(name: "populate[audiences]", value: "true"),
            URLQueryItem(name: "populate[levels]", value: "true"),
            URLQueryItem(name: "sort", value: "publishedAt:desc"),
            URLQueryItem(name: "pagination[pageSize]", value: "100")
        ])
    }
}
