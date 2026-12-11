// OutputTracking by Jon Reid, https://qualitycoding.org
// Copyright 2026 Jonathan M. Reid. https://github.com/jonreid/OutputTracking/blob/main/LICENSE.txt
// SPDX-License-Identifier: MIT

import Foundation

public final class OutputLog: @unchecked Sendable {
    private(set) weak var outputRegistry: OutputRegistry?
    private var output: [Any] = []
    private let lock = NSLock()

    public init(outputRegistry: OutputRegistry) {
        self.outputRegistry = outputRegistry
    }
    
    public func add(_ data: Any) {
        lock.withLock { output.append(data) }
    }
    
    public var data: [Any] {
        lock.withLock { output }
    }
    
    public func clear() {
        lock.withLock { output.removeAll() }
    }
    
    public func stop() async {
        await outputRegistry?.remove(self)
    }
}
