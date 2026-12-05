//
//  TimeInterval.swift
//  Films
//
//  Created by Admin on 5/12/26.
//

import Foundation

extension TimeInterval {
    var toNanoseconds: TimeInterval {
        self * 1_000_000_000
    }
    
    var toUInt64: UInt64 {
        guard self.isFinite, self > 0 else { return 0 }
        return self >= Double(UInt64.max) ? UInt64.max : UInt64(self)
    }
}
