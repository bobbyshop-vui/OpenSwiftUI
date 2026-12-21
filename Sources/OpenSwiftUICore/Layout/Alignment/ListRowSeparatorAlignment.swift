// Copyright (C) 2026 Lubos Dolezel

import Foundation

@available(OpenSwiftUI_v3_0, *)
extension HorizontalAlignment {
    /// A guide marking where the leading edge of a list row's separator starts.
    ///
    /// The default is the leading edge of the row.
    public static let listRowSeparatorLeading = HorizontalAlignment(ListRowSeparatorLeadingAlignmentID.self)

    /// A guide marking where the trailing edge of a list row's separator ends.
    ///
    /// The default is the trailing edge of the row.
    public static let listRowSeparatorTrailing = HorizontalAlignment(ListRowSeparatorTrailingAlignmentID.self)
}

private enum ListRowSeparatorLeadingAlignmentID: AlignmentID {
    static func defaultValue(in context: ViewDimensions) -> CGFloat {
        context[.leading]
    }
}

private enum ListRowSeparatorTrailingAlignmentID: AlignmentID {
    static func defaultValue(in context: ViewDimensions) -> CGFloat {
        context[.trailing]
    }
}
