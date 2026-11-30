//
//  DTOs.swift
//  FER
//
//  Created by MAC on 29/11/26.
//

import Foundation

struct StrapiListResponse<T: Decodable>: Decodable {
    let data: [T]?
}

struct MediaDto: Decodable {
    let id: Int?
    let url: String?
    let name: String?
    let mime: String?
    let size: Double?
    let width: Int?
    let height: Int?
}

struct AttachmentDto: Decodable {
    let id: Int?
    let type: String?
    let media: [MediaDto]?
    let thumbnail: MediaDto?
    let url: String?
    let title: String?
    let description: String?
}

struct PostDto: Decodable {
    let id: Int?
    let documentId: String?
    let title: String?
    let description: String?
    let body: String?
    let thumbnail: MediaDto?
    let attachments: [AttachmentDto]?
    let createdAt: String?
    let updatedAt: String?
    let publishedAt: String?
    let audiences: [TagDto]?
    let levels: [TagDto]?
}

struct EventDto: Decodable {
    let id: Int?
    let documentId: String?
    let title: String?
    let description: String?
    let location: String?
    let address: String?
    let dateTime: String?
    let endDateTime: String?
    let cost: String?
    let registerLink: String?
    let photo: MediaDto?
    let createdAt: String?
    let updatedAt: String?
    let publishedAt: String?
    let audiences: [TagDto]?
    let levels: [TagDto]?
}

struct TagDto: Decodable {
    let id: Int?
    let name: String?
    let slug: String?
}
