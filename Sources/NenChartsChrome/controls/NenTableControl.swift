import SwiftUI

struct NenTableControl: View {
    let cells: [[String]]
    let cols: Int
    let rows: Int
    let act: (Any) -> Void

    @Environment(\.nenTheme) private var theme
    @Environment(\.isEnabled) private var isEnabled

    private struct TableCells {
        let rows: Int
        let cols: Int
        let cells: [[String]]
    }

    private enum Constant {
        static let maxSize = 20
        static let minSize = 1
        static let defaultSize = 3
        static let removeGlyph = "−"
        static let addGlyph = "+"
        static let rowsLabel = "Rows"
        static let columnsLabel = "Columns"
    }

    private var spec: NenSpec { NenSpec(kind: "table", theme: theme) }
    private var textSpec: NenSpec { NenSpec(kind: "text", theme: theme) }
    private var tableCells: TableCells { Self.build(rows: rows, cols: cols, held: cells) }

    var body: some View {
        let grid = tableCells
        VStack(spacing: 0) {
            header(grid)
            ForEach(0..<grid.rows, id: \.self) { row in
                HStack(spacing: spec.style("cell").gap) {
                    ForEach(0..<grid.cols, id: \.self) { col in
                        cell(grid, row: row, col: col)
                    }
                }
                .padding(spec.style("cell").padding)
                .nenSurface(spec.style("row", enabled: isEnabled))
            }
        }
        .nenSurface(spec.style("root", enabled: isEnabled))
        .nenIdentifier("table")
    }

    private func header(_ grid: TableCells) -> some View {
        HStack(spacing: spec.style("cell").gap) {
            stepper(Constant.rowsLabel, count: grid.rows) { Self.build(rows: $0, cols: grid.cols, held: grid.cells) }
            Spacer(minLength: 0)
            stepper(Constant.columnsLabel, count: grid.cols) { Self.build(rows: grid.rows, cols: $0, held: grid.cells) }
        }
        .nenSurface(spec.style("header", enabled: isEnabled))
    }

    private func stepper(_ label: String, count: Int, resize: @escaping (Int) -> TableCells) -> some View {
        HStack(spacing: spec.style("cell").gap) {
            Text(label)
            stepButton(Constant.removeGlyph, name: "Remove \(label)", isDisabled: count <= Constant.minSize) { send(resize(count - 1)) }
            Text(String(count))
            stepButton(Constant.addGlyph, name: "Add \(label)") { send(resize(count + 1)) }
        }
    }

    private func stepButton(_ glyph: String, name: String, isDisabled: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(glyph)
        }
        .disabled(isDisabled)
        .buttonStyle(NenPressStyle(spec: spec, part: "stepper"))
        .accessibilityLabel(name)
        .nenIdentifier("table." + name.lowercased().replacingOccurrences(of: " ", with: "."))
    }

    private func cell(_ grid: TableCells, row: Int, col: Int) -> some View {
        NenDraftField(
            spec: textSpec,
            part: "field",
            shown: grid.cells[row][col],
            isFlexible: true,
            identifier: "table.cell"
        ) { text in
            var next = grid.cells
            next[row][col] = text
            send(TableCells(rows: grid.rows, cols: grid.cols, cells: next))
            return text
        }
    }

    private func send(_ grid: TableCells) {
        act(["rows": grid.rows, "cols": grid.cols, "cells": grid.cells] as [String: Any])
    }

    private static func clampSize(_ value: Int) -> Int {
        value >= Constant.minSize ? Swift.min(Constant.maxSize, value) : Constant.defaultSize
    }

    private static func build(rows: Int, cols: Int, held: [[String]]) -> TableCells {
        let rowCount = clampSize(rows)
        let colCount = clampSize(cols)
        let filled = (0..<rowCount).map { row in
            (0..<colCount).map { col in
                held.indices.contains(row) && held[row].indices.contains(col) ? held[row][col] : ""
            }
        }
        return TableCells(rows: rowCount, cols: colCount, cells: filled)
    }
}
