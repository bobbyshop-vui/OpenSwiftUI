// Copyright (C) 2026 Lubos Dolezel
//
// STUB: declares the symbol only. Every entry point traps; do not merge until implemented.

#if os(macOS)
public import OpenSwiftUICore
@available(OpenSwiftUI_v5_0, *)
extension View {
    public nonisolated func alert<A: View, T>(_ titleKey: LocalizedStringKey, isPresented: Binding<Bool>, presenting data: T?,
                                    @ViewBuilder actions: (T) -> A) -> some View {
        fatalError("alert(_:isPresented:presenting:actions:) is not implemented yet")
        return self
    }
}
#endif
