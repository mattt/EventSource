import Testing

/// Waits until a condition is true, checking it again after each polling interval.
///
/// Use this function instead of a fixed sleep when a test waits for an outcome,
/// such as a callback that runs on another task.
/// The function returns as soon as the condition is true,
/// so a fast run does not wait for the full timeout,
/// and a slow run gets up to `timeout` to reach the outcome.
///
/// If the condition is still false when the timeout passes,
/// the function records an issue at the caller's source location and returns `false`.
///
/// - Parameters:
///   - comment: A description of the outcome, used in the issue if the wait times out.
///   - timeout: The longest time to wait. The default is 5 seconds.
///   - pollingInterval: The time between checks. The default is 10 milliseconds.
///   - sourceLocation: The source location to use for the issue.
///   - condition: The condition to check.
/// - Returns: `true` if the condition became true before the timeout; otherwise, `false`.
@discardableResult
func waitUntil(
    _ comment: Comment,
    timeout: Duration = .seconds(5),
    pollingInterval: Duration = .milliseconds(10),
    sourceLocation: SourceLocation = #_sourceLocation,
    _ condition: () async throws -> Bool
) async throws -> Bool {
    let clock = ContinuousClock()
    let deadline = clock.now + timeout
    while true {
        if try await condition() {
            return true
        }
        if clock.now >= deadline {
            Issue.record(
                "Timed out after \(timeout) waiting until \(comment.rawValue)",
                sourceLocation: sourceLocation
            )
            return false
        }
        try await Task.sleep(for: pollingInterval)
    }
}
