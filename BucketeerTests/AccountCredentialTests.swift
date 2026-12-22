import BucketeerCore
import XCTest

@MainActor
final class AccountCredentialTests: XCTestCase {
    func testMissingCredentialsCannotBeReplacedByABlankSecret() async throws {
        let keychain = InMemoryKeychain()
        let demo = try await DemoEnvironment.make(keychainStore: keychain)
        let error = await demo.container.accountListViewModel.save(
            account: demo.aws, credentials: AccountCredentials(accessKey: "access", secretKey: "")
        )
        XCTAssertEqual(error, .credentialsMissing)
        do {
            _ = try await keychain.load(for: demo.aws.id)
            XCTFail("No credential should have been written")
        } catch let failure as BucketeerError {
            XCTAssertEqual(failure, .credentialsMissing)
        }
    }
}
