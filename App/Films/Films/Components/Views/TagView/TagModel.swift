//
//  TagModel.swift
//  Films
//
//  Created by Admin on 5/12/26.
//
import SwiftUI

struct TagModel: Identifiable {
    let id: String
    let title: String
    let isSelected: Bool
}

struct ItemSizeKey: PreferenceKey {
    static var defaultValue: [AnyHashable: CGSize] = [:]
    static func reduce(value: inout [AnyHashable: CGSize], nextValue: () -> [AnyHashable: CGSize]) {
        value.merge(nextValue()) { $1 }
    }
}

struct WidthKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}
