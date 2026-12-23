import XCTest
@testable import RingRotation

final class RotationTests: XCTestCase {
    private func makeRotation(_ names: String...) -> Rotation {
        var rotation = Rotation()
        for (offset, name) in names.enumerated() {
            rotation.addSeller(name: name, employeeNumber: "\(100 + offset)")
        }
        return rotation
    }

    private func names(_ rotation: Rotation) -> [String] {
        rotation.sellers.map(\.name)
    }

    func testCurrentIsFirstSellerNotOnBreak() {
        var rotation = makeRotation("Ana", "Ben", "Cara")
        XCTAssertEqual(rotation.current?.name, "Ana")
        rotation.toggleBreak(rotation.sellers[0].id)
        XCTAssertEqual(rotation.current?.name, "Ben")
    }

    func testRingCreditsSellerAndMovesThemToTheBack() {
        var rotation = makeRotation("Ana", "Ben", "Cara")
        let rung = rotation.ring(rotation.sellers[0].id)

        XCTAssertEqual(rung?.sales, 1)
        XCTAssertEqual(names(rotation), ["Ben", "Cara", "Ana"])
        XCTAssertEqual(rotation.current?.name, "Ben")
        XCTAssertEqual(rotation.log.first?.kind, .ring)
        XCTAssertEqual(rotation.log.first?.sellerName, "Ana")
    }

    func testFullRoundGivesEveryoneOneSale() {
        var rotation = makeRotation("Ana", "Ben", "Cara")
        for _ in 0..<3 { rotation.ring(rotation.current!.id) }
        XCTAssertEqual(rotation.sellers.map(\.sales), [1, 1, 1])
        XCTAssertEqual(names(rotation), ["Ana", "Ben", "Cara"])
    }

    func testSellersOnBreakAreSkippedButKeepTheirPlace() {
        var rotation = makeRotation("Ana", "Ben", "Cara")
        rotation.toggleBreak(rotation.sellers[0].id)
        rotation.ring(rotation.current!.id) // Ben

        XCTAssertEqual(names(rotation), ["Ana", "Cara", "Ben"])
        XCTAssertEqual(rotation.current?.name, "Cara")

        rotation.toggleBreak(rotation.sellers[0].id) // Ana back
        XCTAssertEqual(rotation.current?.name, "Ana")
    }

    func testUpNextListsAvailableSellersAfterCurrent() {
        var rotation = makeRotation("Ana", "Ben", "Cara", "Dev", "Eli")
        rotation.toggleBreak(rotation.sellers[2].id) // Cara
        XCTAssertEqual(rotation.upNext(limit: 3).map(\.name), ["Ben", "Dev", "Eli"])
    }

    func testSkipSwapsCurrentWithNextAvailableSeller() {
        var rotation = makeRotation("Ana", "Ben", "Cara")
        rotation.toggleBreak(rotation.sellers[1].id) // Ben on break
        let skipped = rotation.skipCurrent()

        XCTAssertEqual(skipped?.name, "Ana")
        XCTAssertEqual(names(rotation), ["Cara", "Ben", "Ana"])
        XCTAssertEqual(rotation.current?.name, "Cara")
        XCTAssertEqual(rotation.upNext(limit: 1).first?.name, "Ana")
        XCTAssertEqual(rotation.log.first?.kind, .skip)
    }

    func testSkipDoesNothingWhenNoOneElseIsAvailable() {
        var rotation = makeRotation("Ana", "Ben")
        rotation.toggleBreak(rotation.sellers[1].id)
        let before = rotation

        XCTAssertNil(rotation.skipCurrent())
        XCTAssertEqual(rotation, before)
    }

    func testAddSellerTrimsAndRejectsBlankNames() {
        var rotation = Rotation()
        XCTAssertNil(rotation.addSeller(name: "   ", employeeNumber: "1"))
        let added = rotation.addSeller(name: "  Ana ", employeeNumber: " 104522 ")
        XCTAssertEqual(added?.name, "Ana")
        XCTAssertEqual(added?.employeeNumber, "104522")
    }

    func testMoveSellersMatchesOnMoveSemantics() {
        var rotation = makeRotation("Ana", "Ben", "Cara", "Dev")
        rotation.moveSellers(fromOffsets: IndexSet(integer: 0), toOffset: 3)
        XCTAssertEqual(names(rotation), ["Ben", "Cara", "Ana", "Dev"])

        rotation.moveSellers(fromOffsets: IndexSet(integer: 3), toOffset: 0)
        XCTAssertEqual(names(rotation), ["Dev", "Ben", "Cara", "Ana"])
    }

    func testNewShiftKeepsSellersAndResetsCountsBreaksAndLog() {
        var rotation = makeRotation("Ana", "Ben")
        rotation.ring(rotation.current!.id)
        rotation.toggleBreak(rotation.sellers[0].id)
        rotation.startNewShift()

        XCTAssertEqual(names(rotation), ["Ben", "Ana"])
        XCTAssertEqual(rotation.totalSales, 0)
        XCTAssertEqual(rotation.onBreakCount, 0)
        XCTAssertTrue(rotation.log.isEmpty)
    }

    func testStatsCountSalesAndBreaks() {
        var rotation = makeRotation("Ana", "Ben", "Cara")
        rotation.ring(rotation.current!.id)
        rotation.ring(rotation.current!.id)
        rotation.toggleBreak(rotation.sellers[0].id)

        XCTAssertEqual(rotation.totalSales, 2)
        XCTAssertEqual(rotation.onFloorCount, 2)
        XCTAssertEqual(rotation.onBreakCount, 1)
    }

    func testRotationRoundTripsThroughJSON() throws {
        var rotation = makeRotation("Ana", "Ben")
        rotation.ring(rotation.current!.id)
        let data = try JSONEncoder().encode(rotation)
        XCTAssertEqual(try JSONDecoder().decode(Rotation.self, from: data), rotation)
    }
}

final class RotationStoreTests: XCTestCase {
    func testPerformSavesAndUndoRestores() {
        let persistence = InMemoryRotationPersistence()
        let store = RotationStore(persistence: persistence)

        store.perform { $0.addSeller(name: "Ana", employeeNumber: "1") }
        XCTAssertEqual(persistence.stored?.sellers.count, 1)
        XCTAssertTrue(store.canUndo)

        store.undo()
        XCTAssertTrue(store.rotation.sellers.isEmpty)
        XCTAssertEqual(persistence.stored?.sellers.count, 0)
        XCTAssertFalse(store.canUndo)
    }

    func testNoOpChangesAreNotSavedOrUndoable() {
        let persistence = InMemoryRotationPersistence()
        let store = RotationStore(persistence: persistence)

        store.perform { $0.skipCurrent() }
        XCTAssertEqual(persistence.saveCount, 0)
        XCTAssertFalse(store.canUndo)
    }

    func testStoreLoadsSavedRotation() {
        var saved = Rotation()
        saved.addSeller(name: "Ana", employeeNumber: "1")
        let store = RotationStore(persistence: InMemoryRotationPersistence(saved))
        XCTAssertEqual(store.rotation.current?.name, "Ana")
    }
}

final class RingViewModelTests: XCTestCase {
    func testConfirmRingCreditsCurrentAndShowsBanner() {
        var rotation = Rotation()
        rotation.addSeller(name: "Ana", employeeNumber: "104522")
        rotation.addSeller(name: "Ben", employeeNumber: "118830")
        let viewModel = RingViewModel(store: RotationStore(persistence: InMemoryRotationPersistence(rotation)))

        viewModel.confirmRing()

        XCTAssertEqual(viewModel.current?.name, "Ben")
        XCTAssertEqual(viewModel.ringCount, 1)
        XCTAssertEqual(viewModel.banner?.message, "Credited Ana #104522")
        XCTAssertEqual(viewModel.stats.first?.value, 1)

        viewModel.undo()
        XCTAssertEqual(viewModel.current?.name, "Ana")
        XCTAssertNil(viewModel.banner)
    }
}
