// OutputTracking by Jon Reid, https://qualitycoding.org
// Copyright 2026 Jonathan M. Reid. https://github.com/jonreid/OutputTracking/blob/main/LICENSE.txt
// SPDX-License-Identifier: MIT

import Foundation

public final class OutputRegistry: @unchecked Sendable {
    private(set) var logs: [OutputLog] = []
    private let lock = NSLock()

    public init() {}

    public func track(_ data: Any) {
        lock.withLock { logs.forEach { $0.add(data) } }
    }

    public func registeredLog() -> OutputLog {
        let log = OutputLog(outputRegistry: self)
        lock.withLock { logs.append(log) }
        return log
    }

    public func remove(_ outputLog: OutputLog) {
        lock.withLock { logs.removeAll { $0 === outputLog } }
    }
}
