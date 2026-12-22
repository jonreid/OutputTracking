// OutputTracking by Jon Reid, https://qualitycoding.org
// Copyright 2026 Jonathan M. Reid. https://github.com/jonreid/OutputTracking/blob/main/LICENSE.txt
// SPDX-License-Identifier: MIT

@testable import OutputTracking
import Testing

private let concurrentCallCount = 20

@MainActor
@Suite("Output Registry Tests")
final class OutputRegistryTests: Sendable {
    private let sut = OutputRegistry()
    private let log1: OutputLog
    private let log2: OutputLog

    init() {
        log1 = sut.registeredLog()
        log2 = sut.registeredLog()
    }

    @Test("Tracked data reaches every log")
    func trackData() {
        sut.track("Test Data")

        #expect(log1.data as? [String] == ["Test Data"])
        #expect(log2.data as? [String] == ["Test Data"])
    }

    @Test("Creating logs updates registry")
    func createLog() {
        #expect(sut.logs.count == 2)
        #expect(log1.outputRegistry === sut)
        #expect(log2.outputRegistry === sut)
    }

    @Test("Removing logs updates registry")
    func removeLog() {
        sut.remove(log1)

        #expect(sut.logs.count == 1)
        #expect(sut.logs.first === log2)
    }

    @Test("Concurrent registrations keep every log")
    func concurrentRegistrations() async {
        let registry = OutputRegistry()

        await withTaskGroup(of: Void.self) { group in
            for _ in 0..<concurrentCallCount {
                group.addTask { _ = registry.registeredLog() }
            }
        }

        #expect(registry.logs.count == concurrentCallCount)
    }

    @Test("Log keeps every entry while other logs register")
    func trackingDuringConcurrentRegistrations() async {
        let registry = OutputRegistry()
        let log = registry.registeredLog()

        await withTaskGroup(of: Void.self) { group in
            for i in 0..<concurrentCallCount {
                group.addTask { _ = registry.registeredLog() }
                group.addTask { registry.track(i) }
            }
        }

        #expect(log.data.count == concurrentCallCount)
    }

    @Test("Concurrent removals leave no logs")
    func concurrentRemovals() async {
        let registry = OutputRegistry()
        let logs = (0..<concurrentCallCount).map { _ in registry.registeredLog() }

        await withTaskGroup(of: Void.self) { group in
            for log in logs {
                group.addTask { registry.remove(log) }
            }
        }

        #expect(registry.logs.count == 0)
    }
}
