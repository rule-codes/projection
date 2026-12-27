#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Projection
    import Testing

    extension Allocations {
        @Test
        func `Projection counted by hand`() throws {
            let field = Angle.Radian.Value<Swift.Double>(_unchecked: 1)
            let perspective = try Projection<Swift.Double>.perspective(
                fieldOfView: field,
                aspect: 1.5,
                near: 0.5,
                far: 40,
                depth: .unit
            )
            let orthographic = try Projection<Swift.Double>.orthographic(
                width: 8,
                height: 4,
                near: 0.5,
                far: 40,
                depth: .symmetric
            )
            let viewport = try Projection<Swift.Double>.Viewport(
                x: 0,
                y: 0,
                width: 640,
                height: 480,
                direction: .downward
            )
            let flat = Point<2, Swift.Double>(x: 0.25, y: -0.5)
            let pixel = Point<2, Swift.Double>(x: 320, y: 120)
            let center = Point<3, Swift.Double>(x: 1, y: 2, z: -10)
            let normalized = Point<3, Swift.Double>(x: 0.25, y: -0.5, z: 0.5)
            Self.record("Projection.field(focal:height:)", expected: 0) {
                Benchmark.consume(Projection<Swift.Double>.field(focal: 500, height: 480))
            }
            Self.record("Projection.focal(fieldOfView:height:)", expected: 0) {
                Benchmark.consume(Projection<Swift.Double>.focal(fieldOfView: field, height: 480))
            }
            Self.record("Projection.perspective(fieldOfView:aspect:near:far:depth:)", expected: 0) {
                do {
                    Benchmark.consume(
                        try Projection<Swift.Double>.perspective(
                            fieldOfView: field,
                            aspect: 1.5,
                            near: 0.5,
                            far: 40,
                            depth: .unit
                        )
                    )
                } catch {}
            }
            Self.record("Projection.orthographic(width:height:near:far:depth:)", expected: 0) {
                do {
                    Benchmark.consume(
                        try Projection<Swift.Double>.orthographic(width: 8, height: 4, near: 0.5, far: 40, depth: .unit)
                    )
                } catch {}
            }
            Self.record("Projection.init(_:left:right:bottom:top:near:far:depth:)", expected: 0) {
                do {
                    Benchmark.consume(
                        try Projection<Swift.Double>(
                            .perspective,
                            left: -2,
                            right: 6,
                            bottom: -1,
                            top: 3,
                            near: 0.5,
                            far: 40,
                            depth: .symmetric
                        )
                    )
                } catch {}
            }
            Self.record("Projection.Viewport.init(x:y:width:height:direction:)", expected: 0) {
                do {
                    Benchmark.consume(
                        try Projection<Swift.Double>.Viewport(x: 0, y: 0, width: 640, height: 480, direction: .upward)
                    )
                } catch {}
            }
            Self.record("Projection.Viewport.point(_:)", expected: 0) {
                Benchmark.consume(viewport.point(flat))
            }
            Self.record("Projection.Viewport.normalized(_:)", expected: 0) {
                Benchmark.consume(viewport.normalized(pixel))
            }
            Self.record("Projection.eye(_:distance:)", expected: 0) {
                Benchmark.consume(perspective.eye(flat, distance: 10))
            }
            Self.record("Projection.clip(_:)", expected: 0) {
                Benchmark.consume(perspective.clip(center))
            }
            Self.record("Projection.eye(_:)", expected: 0) {
                Benchmark.consume(perspective.eye(normalized))
            }
            Self.record("Projection.normalized(_:)", expected: 0) {
                Benchmark.consume(perspective.normalized(center))
            }
            Self.record("Projection.radius(of:at:)", expected: 0) {
                Benchmark.consume(perspective.radius(of: 1, at: center))
            }
            Self.record("Projection.radius(of:at:in:)", expected: 0) {
                Benchmark.consume(perspective.radius(of: 1, at: center, in: viewport))
            }
            Self.record("Projection.interpolated(to:at:)", expected: 0) {
                Benchmark.consume(orthographic.interpolated(to: perspective, at: 0.5))
            }
            Self.record("Projection.coefficients", expected: 0) {
                Benchmark.consume(perspective.coefficients)
            }
        }

        @Test
        func `Projection coding counted by hand`() throws {
            let viewport = try Projection<Swift.Double>.Viewport(x: 0, y: 0, width: 640, height: 480, direction: .downward)
            let projection = try Projection<Swift.Double>.orthographic(width: 8, height: 4, near: 0.5, far: 40, depth: .unit)
            let numbers = ["left": -4, "right": 4, "bottom": -2, "top": 2, "near": 0.5, "far": 40, "width": 640, "height": 480]
            let source = Source(
                fields: Fields(
                    numbers: numbers.merging(["x": 0, "y": 0]) { $1 },
                    texts: ["kind": "orthographic", "depth": "unit", "direction": "downward"]
                )
            )
            #expect(try Projection<Swift.Double>(from: source) == projection)
            #expect(try Projection<Swift.Double>.Viewport(from: source) == viewport)
            // CEILING: The keyed container an encoder gives is a box.
            Self.record("Projection.encode(to:)", expected: 1) {
                do { try projection.encode(to: Sink()) } catch {}
            }
            // CEILING: The keyed container a decoder gives is a box.
            Self.record("Projection.init(from:)", expected: 1) {
                do { Benchmark.consume(try Projection<Swift.Double>(from: source)) } catch {}
            }
            // CEILING: The keyed containers an encoder gives are boxes.
            Self.record("Projection.Viewport.encode(to:)", expected: 1) {
                do { try viewport.encode(to: Sink()) } catch {}
            }
            // CEILING: Each keyed container the decoder gives is a box, and the direction is an enum without raw
            //   values, whose synthesized decoding reads its case from the keys of a nested container.
            Self.record("Projection.Viewport.init(from:)", expected: 6) {
                do { Benchmark.consume(try Projection<Swift.Double>.Viewport(from: source)) } catch {}
            }
        }
    }
#endif
