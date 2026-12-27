import Inset
import Testing

@Suite struct `Inset overflow Tests` {
    @Test func `The largest and smallest results are exact`() {
        #expect(Inset<1, Int8>(all: 126) + Inset(all: 1) == Inset(all: 127))
        #expect(Inset<1, Int8>(all: -127) - Inset(all: 1) == Inset(all: -128))
        #expect(Inset<1, Int8>(lower: 126, upper: 1).total == Vector(x: 127))
        #expect(-Inset<1, Int8>(all: -127) == Inset(all: 127))
    }

    @Test func `The amount along one axis does not depend on the other`() {
        #expect(Inset<2, Int8>(top: 127, leading: 1, bottom: 1, trailing: 2).horizontal == 3)
        #expect(Inset<2, Int8>(top: 1, leading: 127, bottom: 2, trailing: 1).vertical == 3)
    }

    #if os(macOS) || os(Linux) || os(Windows)
        @Test(.timeLimit(.minutes(1)))
        func `A sum stops at either boundary`() async {
            await #expect(processExitsWith: .failure) {
                #expect(Inset<1, Int8>(lower: 127, upper: 0) + Inset(all: 1) == .zero)
            }
            await #expect(processExitsWith: .failure) {
                #expect(Inset<1, Int8>(lower: 0, upper: 127) + Inset(all: 1) == .zero)
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `A difference stops at either boundary`() async {
            await #expect(processExitsWith: .failure) {
                #expect(Inset<1, Int8>(lower: -128, upper: 0) - Inset(all: 1) == .zero)
            }
            await #expect(processExitsWith: .failure) {
                #expect(Inset<1, Int8>(lower: 0, upper: -128) - Inset(all: 1) == .zero)
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `A total stops where both boundaries together do not fit`() async {
            await #expect(processExitsWith: .failure) {
                #expect(Inset<1, Int8>(lower: 127, upper: 1).total == .zero)
            }
            await #expect(processExitsWith: .failure) {
                #expect(Inset<2, Int8>(top: 0, leading: 127, bottom: 0, trailing: 1).horizontal == 0)
            }
            await #expect(processExitsWith: .failure) {
                #expect(Inset<2, Int8>(top: 1, leading: 0, bottom: 127, trailing: 0).vertical == 0)
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `A negation stops at either boundary`() async {
            await #expect(processExitsWith: .failure) {
                #expect(-Inset<1, Int8>(lower: -128, upper: 0) == .zero)
            }
            await #expect(processExitsWith: .failure) {
                #expect(-Inset<1, Int8>(lower: 0, upper: -128) == .zero)
            }
        }
    #endif
}
