//
//  S3EmptyChecksumElementsTests.swift
//  BucketeerCoreTests
//

import Foundation
import Logging
import NIOCore
@preconcurrency import SotoS3
import Testing
@testable import BucketeerCore

/// MinIO answers `ListParts` with empty `<ChecksumAlgorithm>` and
/// `<ChecksumType>` elements, which are not valid enum values. Resumable
/// uploads call `listParts` and failed on every such server (#99).
@Suite("S3 responses with empty checksum elements")
struct S3EmptyChecksumElementsTests {

    /// `ListParts` response as MinIO sends it, owner IDs removed.
    static let minioListParts = """
        <?xml version="1.0" encoding="UTF-8"?>
        <ListPartsResult xmlns="http://s3.amazonaws.com/doc/2006-03-01/"><Bucket>qa-plain</Bucket>\
        <Key>big.bin</Key><UploadId>upload-1</UploadId><StorageClass>STANDARD</StorageClass>\
        <PartNumberMarker>0</PartNumberMarker><NextPartNumberMarker>0</NextPartNumberMarker>\
        <MaxParts>10000</MaxParts><IsTruncated>false</IsTruncated>\
        <ChecksumAlgorithm></ChecksumAlgorithm><ChecksumType></ChecksumType>\
        <Part><PartNumber>1</PartNumber><LastModified>2026-12-27T15:10:43.633Z</LastModified>\
        <ETag>&#34;5f363e0e58a95f06cbe9bbc662c5dfb6&#34;</ETag><Size>5242880</Size></Part></ListPartsResult>
        """

    @Test("listParts decodes a MinIO response with empty checksum elements")
    func listPartsDecodesMinIOResponse() async throws {
        let response = try await Self.listParts(answering: Self.minioListParts)

        #expect(response.checksumAlgorithm == nil)
        #expect(response.checksumType == nil)
        #expect(response.parts?.first?.partNumber == 1)
        #expect(response.parts?.first?.eTag == "\"5f363e0e58a95f06cbe9bbc662c5dfb6\"")
    }

    @Test("Whitespace-only checksum elements are dropped, valid ones kept")
    func whitespaceOnlyDroppedValidKept() async throws {
        let body = Self.minioListParts.replacing(
            "<ChecksumAlgorithm></ChecksumAlgorithm><ChecksumType></ChecksumType>",
            with: "<ChecksumAlgorithm>SHA256</ChecksumAlgorithm><ChecksumType> \n </ChecksumType>"
        )
        let response = try await Self.listParts(answering: body)

        #expect(response.checksumAlgorithm == .sha256)
        #expect(response.checksumType == nil)
    }

    private static func listParts(answering body: String) async throws -> S3.ListPartsOutput {
        let keychain = MemoryKeychain()
        let account = S3Account(
            name: "MinIO",
            provider: .custom,
            region: "us-east-1",
            endpointOverride: URL(string: "http://127.0.0.1:9000"),
            usesPathStyle: true
        )
        try await keychain.save(AccountCredentials(accessKey: "key", secretKey: "secret"), for: account.id)
        let factory = S3ClientFactory(keychainStore: keychain, httpClient: FixedResponseHTTPClient(body: body))

        let s3 = try await factory.client(for: account)
        do {
            let response = try await s3.listParts(.init(bucket: "qa-plain", key: "big.bin", uploadId: "upload-1"))
            await factory.shutdownAll()
            return response
        } catch {
            await factory.shutdownAll()
            throw error
        }
    }
}

/// Answers every request with the same XML body.
private struct FixedResponseHTTPClient: AWSHTTPClient {
    let body: String

    func execute(request: AWSHTTPRequest, timeout: TimeAmount, logger: Logger) async throws -> AWSHTTPResponse {
        AWSHTTPResponse(
            status: .ok,
            headers: ["Content-Type": "application/xml"],
            body: AWSHTTPBody(string: body)
        )
    }
}

private actor MemoryKeychain: KeychainStoring {
    private var items: [UUID: AccountCredentials] = [:]

    func save(_ credentials: AccountCredentials, for accountID: UUID) async throws {
        items[accountID] = credentials
    }

    func load(for accountID: UUID) async throws -> AccountCredentials {
        guard let credentials = items[accountID] else { throw BucketeerError.credentialsMissing }
        return credentials
    }

    func delete(for accountID: UUID) async throws {
        items[accountID] = nil
    }
}
