#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Inset
    import Testing

    extension Allocations {
        @Test
        func `Inset counted by hand`() {
            let inset = Inset<2, Swift.Double>(top: 1, leading: 2, bottom: 3, trailing: 4)
            let other = Inset<2, Swift.Double>(horizontal: 1, vertical: 2)
            Self.record("Inset.+(_:_:)", expected: 0) { Benchmark.consume(inset + other) }
            Self.record("Inset.-(_:_:)", expected: 0) { Benchmark.consume(inset - other) }
            Self.record("Inset.prefix -(_:)", expected: 0) { Benchmark.consume(-inset) }
            Self.record("Inset.zero", expected: 0) { Benchmark.consume(Inset<3, Swift.Double>.zero) }
            Self.record("Inset.init(all:)", expected: 0) { Benchmark.consume(Inset<4, Swift.Double>(all: 1)) }
            Self.record("Inset.init(symmetric:)", expected: 0) {
                Benchmark.consume(Inset<2, Swift.Double>(symmetric: Vector(x: 1, y: 2)))
            }
            Self.record("Inset.init(lower: Vector<N, Scalar>, upper: Vector<N, Scalar>)", expected: 0) {
                Benchmark.consume(Inset<2, Swift.Double>(lower: Vector(x: 1, y: 2), upper: Vector(x: 3, y: 4)))
            }
            Self.record("Inset.init(lower:upper:)", expected: 0) {
                Benchmark.consume(Inset<1, Swift.Double>(lower: 1, upper: 2))
                Benchmark.consume(Inset<2, Swift.Double>(lower: Vector(x: 1, y: 2), upper: Vector(x: 3, y: 4)))
            }
            Self.record("Inset.map(_:)", expected: 0) { Benchmark.consume(inset.map { $0 * 2 }) }
            Self.record("Inset.reversed", expected: 0) { Benchmark.consume(inset.reversed) }
            Self.record("Inset.subscript(_:)", expected: 0) { Benchmark.consume(inset[1]) }
            Self.record("Inset.total", expected: 0) { Benchmark.consume(inset.total) }
        }
    }
#endif
