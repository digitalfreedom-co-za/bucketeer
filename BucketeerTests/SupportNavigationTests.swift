import BucketeerCore
import WebKit
import XCTest

final class SupportNavigationTests: XCTestCase {
    func testSupportRedirectsAndFormsStayEmbeddedWhileExternalLinksOpenOutside() throws {
        let form = try XCTUnwrap(URL(string: "https://support.digitalfreedom.co.za/help/123"))
        XCTAssertFalse(SupportView.opensExternally(AppEnvironment.supportPortalURL, type: .linkActivated))
        XCTAssertFalse(SupportView.opensExternally(form, type: .other))
        XCTAssertFalse(SupportView.opensExternally(form, type: .formSubmitted))
        XCTAssertTrue(SupportView.opensExternally(form, type: .linkActivated))
        let email = try XCTUnwrap(URL(string: "mailto:test@example.org"))
        XCTAssertTrue(SupportView.opensExternally(email, type: .other))
    }
}
