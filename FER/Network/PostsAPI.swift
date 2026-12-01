//
//  PostsAPI.swift
//  FER
//
//  Created by MAC on 29/11/26.
//

import Foundation

struct PostsAPI {
    func getPosts() async throws -> StrapiListResponse<PostDto> {
        try await APIClient.shared.get("posts", query: [
            URLQueryItem(name: "populate[thumbnail]", value: "true"),
            URLQueryItem(name: "populate[attachments][populate]", value: "*"),
            URLQueryItem(name: "populate[audiences]", value: "true"),
            URLQueryItem(name: "populate[levels]", value: "true"),
            URLQueryItem(name: "sort", value: "publishedAt:desc"),
            URLQueryItem(name: "pagination[pageSize]", value: "100")
        ])
    }
}

