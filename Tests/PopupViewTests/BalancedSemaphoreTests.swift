import XCTest
@testable import PopupView

/// Fleet patch 3.1.5 regression: disposing a semaphore whose value is below its initial
/// aborts the process (_dispatch_semaphore_dispose). BalancedSemaphore rebalances in deinit,
/// so releasing it with an unconsumed wait must NOT abort. On the unpatched 3.1.4 the
/// equivalent raw-DispatchSemaphore sequence crashes the test host.
final class BalancedSemaphoreTests: XCTestCase {

    func testDisposeWithUnconsumedWaitDoesNotAbort() {
        var sem: BalancedSemaphore? = BalancedSemaphore()
        sem?.wait()          // consume the initial value; onAnimationCompleted "never fires"
        sem = nil            // @State teardown equivalent; must not abort
        XCTAssertNil(sem)    // reached = no abort
    }

    func testBalancedUseStaysBalanced() {
        var sem: BalancedSemaphore? = BalancedSemaphore()
        sem?.wait()
        sem?.signal()
        sem = nil
        XCTAssertNil(sem)
    }
}
