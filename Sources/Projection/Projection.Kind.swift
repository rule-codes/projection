extension Projection {
    // UNFROZEN: kinds of projection; oblique or infinite perspective may join.
    public enum Kind: String, Hashable, Sendable, CaseIterable {
        case perspective
        case orthographic
    }
}

#if !hasFeature(Embedded)
    extension Projection.Kind: Codable {}
#endif
