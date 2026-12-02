import Testing

@testable import EventSource

#if !os(WASI)
    @Suite("Reconnection Delay Tests")
    struct ReconnectionDelayTests {
        @Test("Zero milliseconds reconnects at once")
        func zero() {
            #expect(reconnectionDelayNanoseconds(milliseconds: 0) == 0)
        }

        @Test("Milliseconds convert to nanoseconds")
        func conversion() {
            #expect(reconnectionDelayNanoseconds(milliseconds: 1) == 1_000_000)
            #expect(reconnectionDelayNanoseconds(milliseconds: 3000) == 3_000_000_000)
        }

        @Test("Largest exact value converts without saturating")
        func largestExactValue() {
            let milliseconds = Int(UInt64.max / 1_000_000)
            #expect(
                reconnectionDelayNanoseconds(milliseconds: milliseconds)
                    == UInt64(milliseconds) * 1_000_000
            )
        }

        @Test("Values that overflow saturate at UInt64.max")
        func saturation() {
            let milliseconds = Int(UInt64.max / 1_000_000) + 1
            #expect(reconnectionDelayNanoseconds(milliseconds: milliseconds) == .max)
            #expect(reconnectionDelayNanoseconds(milliseconds: .max) == .max)
        }

        @Test("Negative values become zero")
        func negative() {
            #expect(reconnectionDelayNanoseconds(milliseconds: -1) == 0)
            #expect(reconnectionDelayNanoseconds(milliseconds: .min) == 0)
        }
    }
#endif
