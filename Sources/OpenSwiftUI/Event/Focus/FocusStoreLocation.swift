import OpenAttributeGraphShims
@_spi(ForOpenSwiftUIOnly) import OpenSwiftUICore

final class FocusStoreLocation<Value: Hashable>: AnyLocation<Value>, @unchecked Sendable {
    let storage: StoredLocation<Value>
    let resetValue: Value

    init(resetValue: Value, host: GraphHost?, signal: WeakAttribute<Void>) {
        self.resetValue = resetValue
        storage = StoredLocation(initialValue: resetValue, host: host, signal: signal)
        super.init()
    }

    override var wasRead: Bool {
        get { storage.wasRead }
        set { storage.wasRead = newValue }
    }

    override func get() -> Value {
        storage.get()
    }

    override func set(_ value: Value, transaction: Transaction) {
        storage.set(value, transaction: transaction)
    }

    override func update() -> (Value, Bool) {
        storage.update()
    }
}
