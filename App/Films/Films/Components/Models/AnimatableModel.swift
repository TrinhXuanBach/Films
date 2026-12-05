//
//  AnimatableModel.swift
//  Films
//
//  Created by Admin on 4/10/26.
//

import SwiftUI

struct AnimatableModel: Equatable {
    var isAnimating: Bool
    let delay: TimeInterval
    let duration: TimeInterval
    
    init(isAnimating: Bool, delay: TimeInterval, duration: TimeInterval) {
        self.isAnimating = isAnimating
        self.delay = delay
        self.duration = duration
    }
    
    mutating func updateIsAnimating(_ isAnimating: Bool) {
        self.isAnimating = isAnimating
    }
}
