import AppKit
import BucketeerCore
import StoreKit
import StoreKitTest
import XCTest

@MainActor
final class EntitlementPurchaseTests: XCTestCase {
    func testLifetimeImmediatelyReplacesTrialAndSurvivesRestore() async throws {
        try XCTSkipIf(ProcessInfo.processInfo.processName == "xctest",
                      "StoreKit test sessions need a process with its own bundle id")
        let config = try XCTUnwrap(Bundle(for: Self.self).url(forResource: "Bucketeer", withExtension: "storekit"))
        let session = try SKTestSession(contentsOf: config)
        session.disableDialogs = true
        session.clearTransactions()
        defer { session.clearTransactions() }

        // StoreKit still needs an app window to anchor purchases with dialogs disabled.
        let window = NSWindow(contentRect: .init(x: 0, y: 0, width: 480, height: 780),
                              styleMask: [.titled], backing: .buffered, defer: false)
        window.alphaValue = 0
        window.ignoresMouseEvents = true
        window.orderBack(nil)
        window.makeMain()
        defer { window.orderOut(nil) }

        let store = EntitlementManager()
        await store.bootstrap()
        XCTAssertTrue(store.isTrialAvailable)
        try await store.startTrial()
        guard case .trial = store.state else { return XCTFail("Expected an active trial") }

        try await store.purchasePro()
        XCTAssertEqual(store.state, .pro)
        XCTAssertFalse(store.isTrialAvailable)

        let reopened = EntitlementManager()
        await reopened.bootstrap()
        XCTAssertEqual(reopened.state, .pro)
        try await reopened.restorePurchases()
        XCTAssertEqual(reopened.state, .pro)

        // An unfinished transaction can be replayed after its refund.
        let original = await Transaction.latest(for: ProductIDs.lifetime)
        let purchase = try XCTUnwrap(original)
        let lifetime = try XCTUnwrap(session.allTransactions().first { $0.productIdentifier == ProductIDs.lifetime })
        try session.refundTransaction(identifier: lifetime.identifier)
        let deadline = ContinuousClock.now + .seconds(5)
        while ContinuousClock.now < deadline {
            if case .verified(let transaction) = await Transaction.latest(for: ProductIDs.lifetime),
               transaction.revocationDate != nil {
                await reopened.refresh(including: purchase)
                guard case .trial = reopened.state else { return XCTFail("A refund must leave only the trial") }
                return
            }
            try await Task.sleep(for: .milliseconds(50))
        }
        XCTFail("StoreKit did not report the refund")
    }
}
