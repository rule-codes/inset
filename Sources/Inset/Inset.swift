public import Ordinal
public import Vector

public struct Inset<let N: Int, Scalar> {
    public var lower: Vector<N, Scalar>
    public var upper: Vector<N, Scalar>

    public init(
        lower: Vector<N, Scalar>,
        upper: Vector<N, Scalar>
    ) {
        self.lower = lower
        self.upper = upper
    }
}

extension Inset {
    public var reversed: Self { Self(lower: upper, upper: lower) }

    public func map<Result, Failure: Swift.Error>(
        _ transform: (Scalar) throws(Failure) -> Result
    ) throws(Failure) -> Inset<N, Result> {
        let lower: InlineArray<N, Result> = try InlineArray { (axis: Int) throws(Failure) in
            try transform(self.lower.components[axis])
        }
        let upper: InlineArray<N, Result> = try InlineArray { (axis: Int) throws(Failure) in
            try transform(self.upper.components[axis])
        }
        return Inset<N, Result>(lower: Vector(lower), upper: Vector(upper))
    }
}

extension Inset: Equatable where Scalar: Equatable {}
extension Inset: Hashable where Scalar: Hashable {}
extension Inset: Sendable where Scalar: Sendable {}

extension Inset: AdditiveArithmetic where Scalar: AdditiveArithmetic {
    public static var zero: Self { Self(all: .zero) }

    public static func + (lhs: Self, rhs: Self) -> Self {
        Self(lower: lhs.lower + rhs.lower, upper: lhs.upper + rhs.upper)
    }

    public static func - (lhs: Self, rhs: Self) -> Self {
        Self(lower: lhs.lower - rhs.lower, upper: lhs.upper - rhs.upper)
    }

    public var total: Vector<N, Scalar> { lower + upper }
}

#if !hasFeature(Embedded)
    extension Inset: Encodable where Scalar: Encodable {}
    extension Inset: Decodable where Scalar: Decodable {}
#endif

extension Inset {

    public init(all amount: Scalar) {
        self.init(lower: Vector(repeating: amount), upper: Vector(repeating: amount))
    }

    public init(symmetric amounts: Vector<N, Scalar>) {
        self.init(lower: amounts, upper: amounts)
    }
}

extension Inset where Scalar: SignedNumeric {
    public static prefix func - (value: Self) -> Self {
        value.map { -$0 }
    }
}

extension Inset {

    public subscript(axis: Ordinal) -> (lower: Scalar, upper: Scalar) {
        (lower.components[axis], upper.components[axis])
    }
}

extension Inset where N == 1 {
    public init(
        lower: Scalar,
        upper: Scalar
    ) {
        self.init(lower: Vector(x: lower), upper: Vector(x: upper))
    }
}

extension Inset where N == 2 {
    public init(
        x: (lower: Scalar, upper: Scalar),
        y: (lower: Scalar, upper: Scalar)
    ) {
        self.init(lower: Vector(x: x.lower, y: y.lower), upper: Vector(x: x.upper, y: y.upper))
    }
}

extension Inset where N == 3 {
    public init(
        x: (lower: Scalar, upper: Scalar),
        y: (lower: Scalar, upper: Scalar),
        z: (lower: Scalar, upper: Scalar)
    ) {
        self.init(
            lower: Vector(x: x.lower, y: y.lower, z: z.lower),
            upper: Vector(x: x.upper, y: y.upper, z: z.upper)
        )
    }
}

extension Inset where N == 2 {
    public init(top: Scalar, leading: Scalar, bottom: Scalar, trailing: Scalar) {
        self.init(x: (lower: leading, upper: trailing), y: (lower: bottom, upper: top))
    }

    public init(horizontal: Scalar, vertical: Scalar) {
        self.init(symmetric: Vector(x: horizontal, y: vertical))
    }

    public var top: Scalar {
        get { upper[1] }
        set { upper[1] = newValue }
    }

    public var leading: Scalar {
        get { lower[0] }
        set { lower[0] = newValue }
    }

    public var bottom: Scalar {
        get { lower[1] }
        set { lower[1] = newValue }
    }

    public var trailing: Scalar {
        get { upper[0] }
        set { upper[0] = newValue }
    }
}

extension Inset where N == 2, Scalar: AdditiveArithmetic {
    public var horizontal: Scalar { total[0] }
    public var vertical: Scalar { total[1] }
}
