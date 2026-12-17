// Copyright (C) 2026 Lubos Dolezel

#if canImport(Darwin)
public import CoreGraphics
#else
public import Foundation
#endif

/// A grid layout suitable for use with ``AnyLayout``.
@available(OpenSwiftUI_v4_0, *)
@frozen
public struct GridLayout: Layout, _VariadicView.UnaryViewRoot {
    public var alignment: Alignment
    public var horizontalSpacing: CGFloat?
    public var verticalSpacing: CGFloat?

    public init(alignment: Alignment = .center, horizontalSpacing: CGFloat? = nil, verticalSpacing: CGFloat? = nil) {
        self.alignment = alignment
        self.horizontalSpacing = horizontalSpacing
        self.verticalSpacing = verticalSpacing
    }

    public typealias Body = Never

    nonisolated public static func _makeView(
        root: _GraphValue<Self>,
        inputs: _ViewInputs,
        body: (_Graph, _ViewInputs) -> _ViewListOutputs
    ) -> _ViewOutputs {
        makeLayoutView(root: root, inputs: inputs, body: body)
    }

    public func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        arrange(subviews, proposal: proposal).size
    }

    public func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let grid = arrange(subviews, proposal: ProposedViewSize(bounds.size))
        for (rowIndex, row) in grid.rows.enumerated() {
            for cell in row.cells {
                let subview = subviews[cell.index]
                let width = grid.columns.extent(of: cell.columns)
                let height = grid.rowsAxis.sizes[rowIndex]
                let origin = CGPoint(x: bounds.minX + grid.columns.offsets[cell.columns.lowerBound],
                                     y: bounds.minY + grid.rowsAxis.offsets[rowIndex])
                let proposal = ProposedViewSize(width: width, height: height)
                if let anchor = subview[GridCellAnchor.self] {
                    let point = CGPoint(x: origin.x + width * anchor.x, y: origin.y + height * anchor.y)
                    subview.place(at: point, anchor: anchor, proposal: proposal)
                    continue
                }

                let dimensions = subview.dimensions(in: proposal)
                let guide = row.fullWidth ? alignment.horizontal : grid.columnAlignment[cell.columns.lowerBound]
                let x: CGFloat
                if guide == .leading {
                    x = 0
                } else if guide == .trailing {
                    x = width
                } else {
                    x = width / 2
                }
                let y = grid.rowGuides[rowIndex]
                subview.place(at: CGPoint(x: origin.x + x - dimensions[guide],
                                          y: origin.y + y - dimensions[row.alignment]),
                              anchor: .topLeading, dimensions: dimensions)
            }
        }
    }

    private struct Cell {
        var index: Int
        var columns: Range<Int>
    }

    private struct Row {
        var cells: [Cell]
        var alignment: VerticalAlignment
        var fullWidth: Bool
    }

    private struct Arrangement {
        var rows: [Row]
        var columns: Tracks
        var rowsAxis: Tracks
        var columnAlignment: [HorizontalAlignment]
        var rowGuides: [CGFloat]

        var size: CGSize { .init(width: columns.length, height: rowsAxis.length) }
    }

    private func arrange(_ subviews: Subviews, proposal: ProposedViewSize) -> Arrangement {
        var rows: [Row] = []
        var previousRow: GridRowTrait.Row?
        for index in subviews.indices {
            let view = subviews[index]
            let row = view._trait(key: GridRowTrait.self)
            let span = row == nil ? 1 : view[GridCellColumns.self]
            if let row, row.id == previousRow?.id {
                let last = rows.count - 1
                let start = rows[last].cells.last!.columns.upperBound
                rows[last].cells.append(Cell(index: index, columns: start..<(start + span)))
            } else {
                rows.append(Row(cells: [Cell(index: index, columns: 0..<span)],
                                alignment: row?.alignment ?? alignment.vertical, fullWidth: row == nil))
            }
            previousRow = row
        }

        let columnCount = rows.map { $0.cells.last!.columns.upperBound }.max() ?? 0
        for index in rows.indices where rows[index].fullWidth {
            rows[index].cells[0].columns = 0..<columnCount
        }

        let columnGaps = horizontalGaps(in: rows, subviews: subviews, columnCount: columnCount)
        var columnLimits = TrackLimits(count: columnCount, gaps: columnGaps)
        var columnOverrides = Array<HorizontalAlignment?>(repeating: nil, count: columnCount)
        let cells = rows.flatMap(\.cells).sorted { $0.columns.count < $1.columns.count }
        for cell in cells {
            let child = subviews[cell.index]
            let ideal = child.sizeThatFits(.unspecified).width
            let minimum = child.sizeThatFits(.init(width: 0, height: nil)).width
            let maximum = child[GridCellUnsizedAxes.self].contains(.horizontal)
                ? ideal : child.sizeThatFits(.init(width: .infinity, height: nil)).width
            columnLimits.include(minimum: minimum, ideal: ideal, maximum: maximum, in: cell.columns)
            if cell.columns.count == 1, let guide = child[GridColumnAlignment.self] {
                columnOverrides[cell.columns.lowerBound] = columnOverrides[cell.columns.lowerBound] ?? guide
            }
        }
        let columns = columnLimits.fit(proposal.width)

        let rowSpacing = rows.map { row in
            row.cells.reduce(into: ViewSpacing()) { $0.formUnion(subviews[$1.index].spacing) }
        }
        let rowGaps = rowSpacing.indices.dropLast().map { index in
            verticalSpacing ?? rowSpacing[index].distance(to: rowSpacing[index + 1], along: .vertical)
        }
        var rowLimits = TrackLimits(count: rows.count, gaps: rowGaps)
        for (index, row) in rows.enumerated() {
            var above: CGFloat = 0, below: CGFloat = 0
            var minimum: CGFloat = 0, maximum: CGFloat = 0
            for cell in row.cells {
                let child = subviews[cell.index]
                let width = columns.extent(of: cell.columns)
                let dimensions = child.dimensions(in: .init(width: width, height: nil))
                let guide = dimensions[row.alignment]
                above = max(above, guide)
                below = max(below, dimensions.height - guide)
                minimum = max(minimum, child.sizeThatFits(.init(width: width, height: 0)).height)
                maximum = max(maximum, child[GridCellUnsizedAxes.self].contains(.vertical)
                    ? dimensions.height : child.sizeThatFits(.init(width: width, height: .infinity)).height)
            }
            rowLimits.include(minimum: minimum, ideal: above + below, maximum: maximum, in: index..<(index + 1))
        }
        let rowsAxis = rowLimits.fit(proposal.height)
        let rowGuides = rows.enumerated().map { index, row in
            var above: CGFloat = 0, below: CGFloat = 0
            let height = rowsAxis.sizes[index]
            for cell in row.cells {
                let width = columns.extent(of: cell.columns)
                let dimensions = subviews[cell.index].dimensions(in: .init(width: width, height: height))
                let guide = dimensions[row.alignment]
                above = max(above, guide)
                below = max(below, dimensions.height - guide)
            }
            if row.alignment == .top { return above }
            if row.alignment == .bottom { return height - below }
            return above + (height - above - below) / 2
        }
        return Arrangement(rows: rows, columns: columns, rowsAxis: rowsAxis,
                           columnAlignment: columnOverrides.map { $0 ?? alignment.horizontal }, rowGuides: rowGuides)
    }

    private func horizontalGaps(in rows: [Row], subviews: Subviews, columnCount: Int) -> [CGFloat] {
        let gapCount = max(0, columnCount - 1)
        if let horizontalSpacing { return Array(repeating: horizontalSpacing, count: gapCount) }
        var gaps = Array(repeating: CGFloat.zero, count: gapCount)
        for row in rows {
            for (left, right) in zip(row.cells, row.cells.dropFirst()) {
                let index = right.columns.lowerBound - 1
                let spacing = subviews[left.index].spacing.distance(to: subviews[right.index].spacing, along: .horizontal)
                gaps[index] = max(gaps[index], spacing)
            }
        }
        return gaps
    }

    /// A set of shared row or column sizes and the spaces between them.
    private struct Tracks {
        var sizes: [CGFloat]
        var offsets: [CGFloat]
        var length: CGFloat

        init(sizes: [CGFloat], gaps: [CGFloat]) {
            self.sizes = sizes
            var offsets: [CGFloat] = []
            var next: CGFloat = 0
            for index in sizes.indices {
                offsets.append(next)
                next += sizes[index]
                if index < gaps.count { next += gaps[index] }
            }
            self.offsets = offsets
            length = next
        }

        func extent(of range: Range<Int>) -> CGFloat {
            guard let last = range.last else { return 0 }
            return offsets[last] + sizes[last] - offsets[range.lowerBound]
        }
    }

    private struct TrackLimits {
        var minimums: [CGFloat]
        var ideals: [CGFloat]
        var maximums: [CGFloat]
        var gaps: [CGFloat]

        init(count: Int, gaps: [CGFloat]) {
            minimums = Array(repeating: 0, count: count)
            ideals = minimums
            maximums = minimums
            self.gaps = gaps
        }

        mutating func include(minimum: CGFloat, ideal: CGFloat, maximum: CGFloat, in span: Range<Int>) {
            let gap = gaps[span.lowerBound..<(span.upperBound - 1)].reduce(0, +)
            Self.raise(&minimums, across: span, to: minimum - gap)
            Self.raise(&ideals, across: span, to: ideal - gap)
            Self.raise(&maximums, across: span, to: max(ideal, maximum) - gap)
        }

        func fit(_ proposed: CGFloat?) -> Tracks {
            let ideal = zip(minimums, ideals).map { max($0.0, $0.1) }
            guard let proposed, proposed.isFinite else { return Tracks(sizes: ideal, gaps: gaps) }
            var sizes = minimums
            var remaining = proposed - gaps.reduce(0, +) - sizes.reduce(0, +)
            Self.distribute(&remaining, among: &sizes, upTo: ideal)
            Self.distribute(&remaining, among: &sizes, upTo: maximums)
            return Tracks(sizes: sizes, gaps: gaps)
        }

        private static func raise(_ sizes: inout [CGFloat], across span: Range<Int>, to target: CGFloat) {
            let existing = sizes[span].reduce(0, +)
            guard existing < target else { return }
            let extra = (target - existing) / CGFloat(span.count)
            for index in span { sizes[index] += extra }
        }

        private static func distribute(_ extra: inout CGFloat, among sizes: inout [CGFloat], upTo limits: [CGFloat]) {
            let expandable = sizes.indices.filter { sizes[$0] < limits[$0] }.sorted {
                limits[$0] - sizes[$0] < limits[$1] - sizes[$1]
            }
            for (offset, index) in expandable.enumerated() {
                guard extra > 0 else { break }
                let share = extra / CGFloat(expandable.count - offset)
                let increment = min(share, limits[index] - sizes[index])
                sizes[index] += increment
                extra -= increment
            }
        }
    }
}
