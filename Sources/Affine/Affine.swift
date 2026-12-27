public struct Affine<Point, Displacement, Failure: Swift::Error> {
    private let translate: (Point, Displacement) throws(Failure) -> Point
    private let difference: (Point, Point) throws(Failure) -> Displacement

    public init(
        translating: @escaping (Point, Displacement) throws(Failure) -> Point,
        displacement: @escaping (Point, Point) throws(Failure) -> Displacement
    ) {
        self.translate = translating
        self.difference = displacement
    }
}

extension Affine {

    public func translated(_ point: Point, by displacement: Displacement) throws(Failure) -> Point {
        try translate(point, displacement)
    }

    public func displacement(from start: Point, to end: Point) throws(Failure) -> Displacement {
        try difference(start, end)
    }
}

#if Tagged
    public import Tagged

    extension Affine {

        public func tagged<Tag: ~Copyable & ~Escapable>(
            _ tag: Tag.Type = Tag.self
        ) -> Affine<Tagged<Tag, Point>, Displacement, Failure> {
            .init(
                translating: { point, offset throws(Failure) in
                    Tagged(_unchecked: try self.translated(point.underlying, by: offset))
                },
                displacement: { start, end throws(Failure) in
                    try self.displacement(from: start.underlying, to: end.underlying)
                }
            )
        }
    }
#endif

#if Vector
    public import Vector

    extension Affine {

        @inlinable
        public static func componentwise<let N: Int, PositionScalar, DisplacementScalar>(
            coordinates: @escaping (Point) -> Vector<N, PositionScalar>,
            point: @escaping (Vector<N, PositionScalar>) -> Point,
            components: @escaping (Displacement) -> Vector<N, DisplacementScalar>,
            displacement: @escaping (Vector<N, DisplacementScalar>) -> Displacement,
            translating:
                @escaping (PositionScalar, DisplacementScalar) throws(Failure) -> PositionScalar,
            subtracting:
                @escaping (PositionScalar, PositionScalar) throws(Failure) -> DisplacementScalar
        ) -> Self {
            func combined<First, Second, Result>(
                _ first: Vector<N, First>,
                _ second: Vector<N, Second>,
                by combine: (First, Second) throws(Failure) -> Result
            ) throws(Failure) -> Vector<N, Result> {
                Vector(
                    try InlineArray<N, Result> { (index: Int) throws(Failure) in
                        try combine(first.components[index], second.components[index])
                    }
                )
            }
            return Self(
                translating: { value, offset throws(Failure) in
                    point(try combined(coordinates(value), components(offset), by: translating))
                },
                displacement: { start, end throws(Failure) in
                    displacement(try combined(coordinates(start), coordinates(end), by: subtracting))
                }
            )
        }
    }
#endif
