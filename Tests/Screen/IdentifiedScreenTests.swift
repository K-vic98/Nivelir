import XCTest

@testable import Nivelir

final class IdentifiedScreenTests: XCTestCase {

    private struct TestContainer: ScreenKeyedContainer {
        let screenKey: ScreenKey
    }

    private struct TestScreen<Identifier: Hashable>: IdentifiedScreen {
        let id: Identifier

        func build(navigator: ScreenNavigator) -> TestContainer {
            TestContainer(screenKey: key)
        }
    }

    func testThatTheIDIsTheOnlyTrait() {
        let screen = TestScreen(id: "profile")
        let key = screen.key

        XCTAssertEqual(key.name, screen.name)
        XCTAssertEqual(key.traits, ["profile"])
    }

    func testThatExplicitTraitsOverrideTheID() {
        struct CustomScreen: IdentifiedScreen, ScreenContainer {
            let id: String

            var traits: Set<AnyHashable> {
                ["custom"]
            }
        }

        XCTAssertEqual(CustomScreen(id: "profile").key.traits, ["custom"])
    }

    func testThatAScreenCanUseItselfAsItsID() {
        struct SelfIDScreen: IdentifiedScreen, ScreenContainer, Hashable {
            let value: Int

            var id: Self { self }
        }

        let screen = SelfIDScreen(value: 1)
        let key = screen.key

        XCTAssertEqual(key.traits, [screen])
        XCTAssertEqual(key, SelfIDScreen(value: 1).key)
        XCTAssertNotEqual(key, SelfIDScreen(value: 2).key)
        XCTAssertEqual(screen.description, key.description)
    }

    func testThatEmptyCompositeIDsAreStillSingleTraits() {
        let array = [Int]()
        let set = Set<Int>()

        XCTAssertEqual(TestScreen(id: array).key.traits, [array])
        XCTAssertEqual(TestScreen(id: set).key.traits, [set])
    }

    func testThatDifferentScreenNamesDistinguishTheSameID() {
        struct ProfileScreen: IdentifiedScreen, ScreenContainer {
            let id: String
        }

        XCTAssertNotEqual(ProfileScreen(id: "profile").key, TestScreen(id: "profile").key)
    }

    func testThatCompositeIDsPreserveOrderAndDuplicates() {
        XCTAssertNotEqual(TestScreen(id: [1, 2]).key, TestScreen(id: [2, 1]).key)
        XCTAssertNotEqual(TestScreen(id: [1, 1]).key, TestScreen(id: [1]).key)
    }

    func testThatSetIDsMatchByMembership() {
        let first = TestScreen(id: Set(["wifi", "parking"]))
        let second = TestScreen(id: Set(["parking", "wifi"]))

        XCTAssertEqual(first.key, second.key)
        XCTAssertEqual(first.key.hashValue, second.key.hashValue)
        XCTAssertNotEqual(first.key, TestScreen(id: Set(["wifi"])).key)
    }

    func testThatIdentifiableAloneDoesNotChangeTraits() {
        struct PlainScreen: Screen, Identifiable, ScreenContainer {
            let id: String
        }

        XCTAssertTrue(PlainScreen(id: "profile").key.traits.isEmpty)
    }

    @MainActor
    func testThatLookupUsesTheIDAfterTypeErasure() {
        let original = TestScreen(id: [1, 2])
        let screen = original.eraseToAnyScreen()

        XCTAssertEqual(screen.key, original.key)

        let predicate = ScreenPredicate<TestContainer>.container(of: screen)
        let matching = TestContainer(screenKey: TestScreen(id: [1, 2]).key)
        let swapped = TestContainer(screenKey: TestScreen(id: [2, 1]).key)

        XCTAssertTrue(predicate.checkContainer(matching))
        XCTAssertFalse(predicate.checkContainer(swapped))
    }
}
