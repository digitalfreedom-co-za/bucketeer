import BucketeerCore
import XCTest

@MainActor
final class BrowserActionTests: XCTestCase {
    func testPendingDeletionStaysInItsOriginalBucketAfterNavigation() async throws {
        let demo = try await DemoEnvironment.make()
        let browser = demo.container.browserViewModel
        await demo.openPhotosBucket()
        let keys = ["report.pdf"]
        let account = try XCTUnwrap(browser.account)
        let bucket = try XCTUnwrap(browser.bucket)
        await demo.browser.put(bucket: "backups", key: "report.pdf", size: 12)
        await browser.openAccount(demo.azure)
        await browser.openBucket("backups")
        browser.selection = Set(keys)
        await browser.delete(keys: keys, account: account, bucket: bucket)

        let original = await demo.browser.storedKeys(in: "photos-2026")
        let current = await demo.browser.storedKeys(in: "backups")
        XCTAssertFalse(original.contains("report.pdf"))
        XCTAssertTrue(current.contains("report.pdf"))
        XCTAssertEqual(browser.selection, Set(keys))
    }
}
