//
//  Mappers.swift
//  FER
//
//  Created by MAC on 29/11/26.
//

import Foundation

private func nonBlank(_ text: String?) -> String? {
    guard let text,
          !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    else { return nil }
    return text
}

private func slugs(from tags: [TagDto]?) -> Set<String> {
    let lista = tags ?? []
    return Set(lista.compactMap {
        $0.slug?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    })
}

private func absoluteURL(_ path: String) -> String {
    if path.hasPrefix("http://") || path.hasPrefix("https://") {
        return path
    }
    let relative = path.hasPrefix("/") ? String(path.dropFirst()) : path
    return "\(APIConfig.host)/\(relative)"
}

private func absoluteURL(_ media: MediaDto?) -> String? {
    guard let url = nonBlank(media?.url) else { return nil }
    return absoluteURL(url)
}

private func parseDate(_ text: String?) -> Date? {
    guard let text else { return nil }

    let formatter = ISO8601DateFormatter()
    formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
    if let date = formatter.date(from: text) {
        return date
    }

    formatter.formatOptions = [.withInternetDateTime]
    return formatter.date(from: text)
}


extension AttachmentDto {
    func toAttachment(index: Int) -> PostAttachment? {
        let attachmentId = id.map { String($0) } ?? String(index)
        let firstMedia = media?.first
        let mediaUrl = absoluteURL(firstMedia)
        let externalUrl = nonBlank(url)

        switch type ?? "" {
        case "image":
            guard let mediaUrl else { return nil }
            return .image(ImageAttachment(
                id: attachmentId,
                url: mediaUrl,
                width: firstMedia?.width,
                height: firstMedia?.height
            ))

        case "video":
            guard let videoUrl = mediaUrl ?? externalUrl else { return nil }
            return .video(VideoAttachment(
                id: attachmentId,
                url: videoUrl,
                thumbnailUrl: absoluteURL(thumbnail)
            ))

        case "link":
            guard let externalUrl else { return nil }
            return .link(LinkAttachment(
                id: attachmentId,
                url: externalUrl,
                title: title,
                description: description
            ))

        case "file":
            guard let mediaUrl else { return nil }
            let sizeInKB = firstMedia?.size
            return .file(FileAttachment(
                id: attachmentId,
                url: mediaUrl,
                name: firstMedia?.name ?? title ?? "",
                mimeType: firstMedia?.mime ?? "application/octet-stream",
                size: sizeInKB.map { Int($0 * 1024) }
            ))

        default:
            return nil
        }
    }
}


extension PostDto {
    func toModel() -> Post? {
        guard let id else { return nil }

        let published = parseDate(publishedAt) ?? parseDate(createdAt) ?? Date()

        var editedAt: Date?
        if let updated = parseDate(updatedAt),
           updated.timeIntervalSince(published) >= 300 {
            editedAt = updated
        }

        let items = (attachments ?? []).enumerated().compactMap {
            $0.element.toAttachment(index: $0.offset)
        }

        return Post(
            id: id,
            documentId: documentId,
            title: nonBlank(title),
            description: nonBlank(description),
            body: body ?? "",
            thumbnail: absoluteURL(thumbnail),
            attachments: items,
            authorId: 0,
            createdAt: published,
            updatedAt: editedAt,
            audiences: slugs(from: audiences),
            levels: slugs(from: levels)
        )
    }
}

extension EventDto {
    func toModel() -> Event? {
        guard let id,
              let title,
              let start = parseDate(dateTime)
        else { return nil }

        let published = parseDate(publishedAt) ?? parseDate(createdAt) ?? Date()

        return Event(
            id: id,
            documentId: documentId,
            title: title,
            description: description ?? "",
            location: location ?? "",
            address: nonBlank(address),
            dateTime: start,
            endDateTime: parseDate(endDateTime),
            cost: cost ?? "",
            registerLink: registerLink ?? "",
            photo: absoluteURL(photo) ?? "",
            createdAt: published,
            audiences: slugs(from: audiences),
            levels: slugs(from: levels)
        )
    }
}
