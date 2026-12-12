#if (os(macOS) || os(Linux)) && !DEBUG
    import Affine
    import Benchmark
    import Tagged
    import Testing
    import Vector

    extension Allocations {
        typealias Plane = Vector<2, Double>

        enum Mark {}

        @Test
        func `Affine componentwise by hand`() {
            Self.record(
                "Affine.componentwise(coordinates:point:components:displacement:translating:subtracting:)",
                expected: 2
            ) {
                Benchmark.consume(
                    Affine<Plane, Plane, Never>.componentwise(
                        coordinates: { $0 },
                        point: { $0 },
                        components: { $0 },
                        displacement: { $0 },
                        translating: { $0 + $1 },
                        subtracting: { $0 - $1 }
                    )
                )
            }
        }

        @Test
        func `Affine tagged by hand`() {
            let line = Affine<Double, Double, Never>(translating: { $0 + $1 }, displacement: { $1 - $0 })
            Self.record("Affine.tagged(_:)", expected: 2) { Benchmark.consume(line.tagged(Mark.self)) }
        }
    }
#endif
