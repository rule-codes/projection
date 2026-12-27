extension Projection {
    @frozen
    public struct Viewport {
        public let x: Scalar
        public let y: Scalar
        public let width: Scalar
        public let height: Scalar
        public let direction: Direction.Vertical

        @inlinable
        public init(x: Scalar, y: Scalar, width: Scalar, height: Scalar, direction: Direction.Vertical) throws(Error) {
            guard x.isFinite, y.isFinite, width.isFinite, height.isFinite else { throw .nonfinite }
            guard width > 0, height > 0 else { throw .empty }
            self.x = x
            self.y = y
            self.width = width
            self.height = height
            self.direction = direction
        }
    }
}

extension Projection.Viewport: Equatable {}
extension Projection.Viewport: Hashable where Scalar: Hashable {}
extension Projection.Viewport: Sendable where Scalar: Sendable {}

extension Projection.Viewport {

    @inlinable
    public func point(_ normalized: Point<2, Scalar>) -> Point<2, Scalar> {
        let one: Scalar = 1
        let across = x + (normalized.x + one) / 2 * width
        switch direction {
        case .downward: return Point(x: across, y: y + (one - normalized.y) / 2 * height)
        case .upward: return Point(x: across, y: y + (normalized.y + one) / 2 * height)
        }
    }

    @inlinable
    public func normalized(_ point: Point<2, Scalar>) -> Point<2, Scalar> {
        let one: Scalar = 1
        let two: Scalar = 2
        let across = two * (point.x - x) / width - one
        switch direction {
        case .downward: return Point(x: across, y: one - two * (point.y - y) / height)
        case .upward: return Point(x: across, y: two * (point.y - y) / height - one)
        }
    }
}

#if !hasFeature(Embedded)
    extension Projection.Viewport {
        private enum CodingKeys: String, CodingKey {
            case x, y, width, height, direction
        }
    }

    extension Projection.Viewport: Encodable where Scalar: Encodable {
        public func encode(to encoder: any Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encode(x, forKey: .x)
            try container.encode(y, forKey: .y)
            try container.encode(width, forKey: .width)
            try container.encode(height, forKey: .height)
            try container.encode(direction, forKey: .direction)
        }
    }

    extension Projection.Viewport: Decodable where Scalar: Decodable {
        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            do {
                try self.init(
                    x: try container.decode(Scalar.self, forKey: .x),
                    y: try container.decode(Scalar.self, forKey: .y),
                    width: try container.decode(Scalar.self, forKey: .width),
                    height: try container.decode(Scalar.self, forKey: .height),
                    direction: try container.decode(Direction.Vertical.self, forKey: .direction)
                )
            } catch let error as Projection.Error {
                throw DecodingError.dataCorrupted(
                    .init(
                        codingPath: decoder.codingPath,
                        debugDescription: "A viewport requires a finite rectangle with positive width and height: \(error)"
                    )
                )
            }
        }
    }
#endif
