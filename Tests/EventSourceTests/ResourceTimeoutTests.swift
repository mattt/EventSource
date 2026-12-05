import Foundation
import Testing

@testable import EventSource

@Suite("Resource Timeout Tests")
struct ResourceTimeoutTests {
    @Test("Seconds convert to nanoseconds")
    func conversion() {
        #expect(resourceTimeoutNanoseconds(seconds: 1) == 1_000_000_000)
        #expect(resourceTimeoutNanoseconds(seconds: 1.5) == 1_500_000_000)
        #expect(resourceTimeoutNanoseconds(seconds: 60) == 60_000_000_000)
        // The default resource timeout of URLSessionConfiguration is seven days.
        #expect(resourceTimeoutNanoseconds(seconds: 604_800) == 604_800_000_000_000)
    }

    @Test("Values less than one second become one second")
    func minimum() {
        #expect(resourceTimeoutNanoseconds(seconds: 0.5) == 1_000_000_000)
        #expect(resourceTimeoutNanoseconds(seconds: 0) == 1_000_000_000)
        #expect(resourceTimeoutNanoseconds(seconds: -0.0) == 1_000_000_000)
        #expect(resourceTimeoutNanoseconds(seconds: -1) == 1_000_000_000)
        #expect(resourceTimeoutNanoseconds(seconds: -.infinity) == 1_000_000_000)
    }

    @Test("NaN becomes one second")
    func nan() {
        #expect(resourceTimeoutNanoseconds(seconds: .nan) == 1_000_000_000)
        #expect(resourceTimeoutNanoseconds(seconds: .signalingNaN) == 1_000_000_000)
    }

    @Test("Infinite and very large values saturate at Int64.max")
    func saturation() {
        #expect(resourceTimeoutNanoseconds(seconds: .infinity) == .max)
        #expect(resourceTimeoutNanoseconds(seconds: .greatestFiniteMagnitude) == .max)
    }

    @Test("A value just below 2^63 nanoseconds converts without saturating")
    func justBelowLimit() {
        let seconds = 0x1p63.nextDown / 1_000_000_000
        let nanoseconds = seconds * 1_000_000_000
        #expect(nanoseconds < 0x1p63)
        #expect(resourceTimeoutNanoseconds(seconds: seconds) == Int64(nanoseconds))
        #expect(resourceTimeoutNanoseconds(seconds: seconds) < .max)
    }

    @Test("Values at or just above 2^63 nanoseconds saturate at Int64.max")
    func atAndAboveLimit() {
        let atLimit = 0x1p63 / 1_000_000_000
        #expect(atLimit * 1_000_000_000 >= 0x1p63)
        #expect(resourceTimeoutNanoseconds(seconds: atLimit) == .max)

        let aboveLimit = 0x1p63.nextUp / 1_000_000_000
        #expect(aboveLimit * 1_000_000_000 > 0x1p63)
        #expect(resourceTimeoutNanoseconds(seconds: aboveLimit) == .max)
    }
}
