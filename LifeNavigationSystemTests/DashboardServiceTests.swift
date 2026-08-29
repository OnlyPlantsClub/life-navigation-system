import XCTest
@testable import LifeNavigationSystem

final class DashboardServiceTests: XCTestCase {

    func testProvidesExactlyFiveSections() {
        XCTAssertEqual(DashboardService.sections.count, 5)
    }

    func testSectionsCoverAllStaticPlaceholderKinds() {
        let kinds = Set(DashboardService.sections.map(\.kind))
        XCTAssertEqual(kinds, Set(DashboardSectionKind.staticCardKinds))
    }

    func testSectionOrderMatchesDeclaredDisplayOrder() {
        XCTAssertEqual(DashboardService.sections.map(\.kind), DashboardSectionKind.staticCardKinds)
    }

    func testSectionIDsAreUnique() {
        let ids = DashboardService.sections.map(\.id)
        XCTAssertEqual(ids.count, Set(ids).count)
    }

    func testEverySectionHasNonEmptyTitleAndSummary() {
        for section in DashboardService.sections {
            XCTAssertFalse(section.title.isEmpty, "\(section.kind) should have a title")
            XCTAssertFalse(section.summary.isEmpty, "\(section.kind) should have a summary")
        }
    }

    func testRecommendedNextActionIsAvailable() {
        XCTAssertEqual(DashboardService.recommendedNextAction?.kind, .recommendedNextAction)
    }

    func testPlaceholderSummariesSignalPlaceholderIntent() {
        for section in DashboardService.sections {
            XCTAssertTrue(
                section.summary.lowercased().contains("placeholder"),
                "\(section.title) summary should signal placeholder content"
            )
        }
    }
}
