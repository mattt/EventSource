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

        @Test("The sleep step stays below the limit of older runtimes")
        func maximumStepBound() {
            // Swift 6.1 and earlier runtimes return at once
            // from a sleep of 2^63 nanoseconds or more.
            #expect(maximumSleepStepNanoseconds == 3_600_000_000_000)
            #expect(maximumSleepStepNanoseconds < UInt64(Int64.max))
        }

        @Test("Zero sleeps once for zero nanoseconds")
        func sleepZero() async throws {
            var steps: [UInt64] = []
            try await sleepInSteps(nanoseconds: 0, maximumStep: 10) { steps.append($0) }
            #expect(steps == [0])
        }

        @Test("A delay up to the maximum step sleeps once")
        func sleepOneStep() async throws {
            var steps: [UInt64] = []
            try await sleepInSteps(nanoseconds: 7, maximumStep: 10) { steps.append($0) }
            #expect(steps == [7])

            steps = []
            try await sleepInSteps(nanoseconds: 10, maximumStep: 10) { steps.append($0) }
            #expect(steps == [10])
        }

        @Test("A longer delay sleeps in steps that add up to the delay")
        func sleepSeveralSteps() async throws {
            var steps: [UInt64] = []
            try await sleepInSteps(nanoseconds: 25, maximumStep: 10) { steps.append($0) }
            #expect(steps == [10, 10, 5])
        }

        @Test("The largest delay sleeps in steps of the default maximum")
        func sleepLargestDelay() async throws {
            var steps: [UInt64] = []
            await #expect(throws: CancellationError.self) {
                try await sleepInSteps(nanoseconds: .max) { step in
                    steps.append(step)
                    if steps.count == 3 { throw CancellationError() }
                }
            }
            #expect(steps == Array(repeating: maximumSleepStepNanoseconds, count: 3))
        }

        @Test("Cancellation stops a long sleep at once")
        func sleepCancellation() async throws {
            let task = Task {
                try await sleepInSteps(nanoseconds: .max)
            }
            try await Task.sleep(nanoseconds: 50_000_000)
            task.cancel()

            let clock = ContinuousClock()
            let start = clock.now
            let result = await task.result
            #expect(clock.now - start < .seconds(5))
            #expect(throws: CancellationError.self) { try result.get() }
        }
    }
#endif
