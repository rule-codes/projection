extension Projection {
    // UNFROZEN: reasons a projection fails, which grow with its checks.
    public enum Error: Swift::Error, Equatable, Sendable {
        case nonfinite
        case empty
        case behindEye
    }
}
