//
//  S3EmptyChecksumElementsMiddleware.swift
//  Bucketeer
//

import Foundation
@preconcurrency import SotoS3
@preconcurrency import NIOCore

/// Removes empty `ChecksumAlgorithm` / `ChecksumType` elements from S3
/// XML responses. MinIO and other S3-compatible servers send them as
/// `<ChecksumAlgorithm></ChecksumAlgorithm>` (possibly with whitespace
/// inside), which Soto rejects as an invalid enum value, failing
/// `ListParts` and every resumable upload. An absent element decodes as
/// `nil`, which is what the server means.
///
/// Only `ListParts` responses are touched, so no other operation's body
/// (for example a listing whose object keys contain literal XML) is ever
/// scanned or altered.
struct S3EmptyChecksumElementsMiddleware: AWSMiddlewareProtocol {
    private static let listPartsOperation = "ListParts"

    func handle(
        _ request: AWSHTTPRequest,
        context: AWSMiddlewareContext,
        next: AWSMiddlewareNextHandler
    ) async throws -> AWSHTTPResponse {
        var response = try await next(request, context)
        guard context.operation == Self.listPartsOperation, !response.body.isStreaming else { return response }
        let xml = String(buffer: try await response.body.collect(upTo: .max))
        guard xml.contains("<Checksum") else { return response }
        let cleaned = xml.replacing(/<(ChecksumAlgorithm|ChecksumType)\s*(?:\/>|>\s*<\/\1>)/, with: "")
        if cleaned.utf8.count != xml.utf8.count {
            response.body = AWSHTTPBody(string: cleaned)
        }
        return response
    }
}
