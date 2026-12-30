#if os(macOS)
  import Foundation
  import IOKit.ps
  import XCTest

  @testable import AuroraAppleInstallerTrustCore

  final class MacPowerSourceMonitorTests: XCTestCase {
    /// The monitor turns macOS's own names into the inspection's values.
    func testMacOSNamesMatchTheInspection() {
      XCTAssertEqual(MacPowerSource(rawValue: kIOPMACPowerKey), .ac)
      XCTAssertEqual(MacPowerSource(rawValue: kIOPMBatteryPowerKey), .battery)
      XCTAssertNil(MacPowerSource(rawValue: kIOPMUPSPowerKey))
    }

    func testTheStreamStartsWithTheCurrentSourceAndEndsWithItsReader() async throws {
      let reader = Task {
        var sources = [MacPowerSource?]()
        for await source in MacPowerSourceMonitor.updates() {
          sources.append(source)
          withUnsafeCurrentTask { $0?.cancel() }
        }
        return sources
      }
      let sources = await reader.value
      XCTAssertEqual(sources, [MacPowerSourceMonitor.current()])
    }
  }
#endif
