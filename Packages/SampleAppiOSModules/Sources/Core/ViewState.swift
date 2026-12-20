/// Loading state for a screen. Prefer this over loose Boolean flags.
public enum ViewState<Value: Sendable>: Sendable {
    case idle
    case loading
    case loaded(Value)
    case failed(String)
}

extension ViewState: Equatable where Value: Equatable {}
