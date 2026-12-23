//
//  BucketeerEnvelopeTests.swift
//  BucketeerCoreTests
//
//  Created by Marcel R. G. Berger on 25.05.26.
//

import Foundation
import CryptoKit
import Testing
@testable import BucketeerCore

@Suite("BucketeerEnvelope")
struct BucketeerEnvelopeTests {

    @Test("Two seals with the same plaintext + key produce different envelopes and both round-trip")
    func nonceVariesPerSeal() throws {
        let key = SymmetricKey(size: .bits256)
        let plaintext = Data("hello bucketeer".utf8)
        let first = try BucketeerEnvelope.seal(plaintext: plaintext, key: key)
        let second = try BucketeerEnvelope.seal(plaintext: plaintext, key: key)
        #expect(first != second, "AES-GCM nonce should be fresh on every seal")
        #expect(try BucketeerEnvelope.open(envelope: first, key: key) == plaintext)
        #expect(try BucketeerEnvelope.open(envelope: second, key: key) == plaintext)
    }

    @Test("Envelope header carries the BCKT magic, version 0x02 and the segment size")
    func headerLayout() throws {
        let key = SymmetricKey(size: .bits256)
        let envelope = try BucketeerEnvelope.seal(plaintext: Data([0x01, 0x02]), key: key)
        #expect(Array(envelope.prefix(4)) == BucketeerEnvelope.magic)
        #expect(envelope[envelope.startIndex + 4] == BucketeerEnvelope.streamingVersion)
        #expect(Array(envelope[8..<12]) == [0x00, 0x10, 0x00, 0x00]) // 1 MiB, big-endian
    }

    @Test("Opening with a different key fails authentication")
    func wrongKeyFails() throws {
        let k1 = SymmetricKey(size: .bits256)
        let k2 = SymmetricKey(size: .bits256)
        let envelope = try BucketeerEnvelope.seal(plaintext: Data("payload".utf8), key: k1)
        do {
            _ = try BucketeerEnvelope.open(envelope: envelope, key: k2)
            #expect(Bool(false), "Expected authentication failure")
        } catch let error as EncryptionError {
            #expect(error == .authenticationFailed)
        }
    }

    @Test("Garbage data is rejected as badEnvelope")
    func garbageRejected() {
        let key = SymmetricKey(size: .bits256)
        let garbage = Data([0x00, 0x01, 0x02, 0x03, 0x04, 0x05])
        do {
            _ = try BucketeerEnvelope.open(envelope: garbage, key: key)
            #expect(Bool(false), "Expected badEnvelope")
        } catch let error as EncryptionError {
            #expect(error == .badEnvelope)
        } catch {
            #expect(Bool(false), "Wrong error type: \(error)")
        }
    }

    @Test("Tampering with the version byte fails authentication (AAD)")
    func versionTamperingDetected() throws {
        let key = SymmetricKey(size: .bits256)
        var envelope = try BucketeerEnvelope.seal(plaintext: Data("payload".utf8), key: key)
        // Downgrade to the legacy version byte: the header is
        // authenticated, so the tag check fails.
        envelope[envelope.startIndex + 4] = BucketeerEnvelope.legacyVersion
        do {
            _ = try BucketeerEnvelope.open(envelope: envelope, key: key)
            #expect(Bool(false), "Expected unsupportedVersion or auth failure")
        } catch let error as EncryptionError {
            #expect(error == .unsupportedVersion || error == .authenticationFailed)
        }
    }

    @Test("Tampering with the reserved bytes flips authentication (AAD)")
    func reservedTamperingDetected() throws {
        let key = SymmetricKey(size: .bits256)
        var envelope = try BucketeerEnvelope.seal(plaintext: Data("payload".utf8), key: key)
        // Flip one of the reserved bytes (positions 5..7).
        envelope[envelope.startIndex + 6] ^= 0xFF
        do {
            _ = try BucketeerEnvelope.open(envelope: envelope, key: key)
            #expect(Bool(false), "Expected authentication failure on AAD tamper")
        } catch let error as EncryptionError {
            #expect(error == .authenticationFailed)
        }
    }
}
