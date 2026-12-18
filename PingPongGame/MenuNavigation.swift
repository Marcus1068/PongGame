// MenuNavigation.swift
//
// Moves a controller selection through an ordered list of menu items.

import Foundation

enum MenuNavigation {
    /// The item `step` places after `current`, kept inside the list. Without a
    /// current selection, or when it is no longer offered, the first item is
    /// selected, so the first press only shows where the selection is.
    static func moved<Item: Equatable>(from current: Item?, by step: Int, in items: [Item]) -> Item? {
        guard let current, let index = items.firstIndex(of: current) else { return items.first }
        let newIndex = min(max(index + step, 0), items.count - 1)
        return items[newIndex]
    }

    /// The value `step` places after `value` in `values`. Past either end it
    /// stops, or with `wrapping` continues from the other end.
    static func stepped<Value: Equatable>(_ value: Value, by step: Int, in values: [Value], wrapping: Bool) -> Value {
        guard !values.isEmpty else { return value }
        guard let index = values.firstIndex(of: value) else { return values[0] }
        let target = index + step
        if wrapping {
            let count = values.count
            return values[((target % count) + count) % count]
        }
        return values[min(max(target, 0), values.count - 1)]
    }
}
