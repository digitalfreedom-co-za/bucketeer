//
//  ProviderCapabilitiesTests.swift
//  BucketeerCoreTests
//
//  Created by Marcel R. G. Berger on 04.11.26.
//

import Foundation
import Testing
@testable import BucketeerCore

/// What each provider enforces decides whether a condition travels as a
/// header or is checked by the app right before the request. A header
/// the provider ignores (or refuses although it holds) must never be
/// relied on. Sources: high14/PROVIDERS.md.
@Suite("Provider capabilities")
struct ProviderCapabilitiesTests {

    struct Expectation: Sendable, CustomTestStringConvertible {
        let provider: S3Provider
        let conditions: S3Provider.ConditionalRequests
        var testDescription: String { "\(provider)" }
    }

    @Test("Only documented (or live-tested) conditions are enforced", arguments: [
        // AWS: conditional writes incl. completion and copy, conditional deletes.
        Expectation(provider: .awsS3, conditions: .all),
        // R2: PutObject conditions, copy-source conditions (not on parts),
        // GET If-Match; none on completion or delete.
        Expectation(provider: .cloudflareR2, conditions: [.writeIfMatch, .writeIfAbsent, .copySourceIfMatch, .readIfMatch]),
        // Spaces: copy-source conditions on CopyObject and UploadPartCopy, GET If-Match.
        Expectation(provider: .digitalOceanSpaces, conditions: [.copySourceIfMatch, .partCopySourceIfMatch, .readIfMatch]),
        // Not documented.
        Expectation(provider: .backblazeB2, conditions: []),
        Expectation(provider: .wasabi, conditions: []),
        Expectation(provider: .storj, conditions: []),
        // Live test: If-Match on PUT always 412, the rest ignored; GET Range + If-Match works.
        Expectation(provider: .civo, conditions: [.readIfMatch]),
        // Unknown server: conservative.
        Expectation(provider: .custom, conditions: []),
        Expectation(provider: .azureBlob, conditions: .all)
    ])
    func conditionMatrix(_ expectation: Expectation) {
        #expect(expectation.provider.conditionalRequests == expectation.conditions)
    }

    @Test("R2 always signs for region auto, whatever was stored")
    func r2SignsForAuto() {
        #expect(S3Provider.cloudflareR2.signingRegion(for: "weur") == "auto")
        #expect(S3Provider.cloudflareR2.fixedRegions == ["auto"])
        #expect(S3Provider.civo.signingRegion(for: "fra1") == "fra1")
    }

    @Test("A condition that holds lets the request go ahead")
    func holdingConditionsPass() throws {
        try PreconditionCheck.verify(.ifMatch("abc"), current: "\"abc\"", key: "k")
        try PreconditionCheck.verify(.ifAbsent, current: nil, key: "k")
    }

    @Test("A changed, missing or existing object fails the check")
    func failingConditionsThrow() {
        #expect(throws: BucketeerError.preconditionFailed(key: "k")) {
            try PreconditionCheck.verify(.ifMatch("abc"), current: "def", key: "k")
        }
        #expect(throws: BucketeerError.preconditionFailed(key: "k")) {
            try PreconditionCheck.verify(.ifMatch("abc"), current: nil, key: "k")
        }
        #expect(throws: BucketeerError.preconditionFailed(key: "k")) {
            try PreconditionCheck.verify(.ifAbsent, current: "abc", key: "k")
        }
    }
}
