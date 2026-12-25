import Testing
@testable import Dozeway

struct WakeChallengeTests {
    @Test func rightOrderSolvesIt() {
        var challenge = WakeChallenge(numbers: [40, 12, 77, 31])
        #expect(challenge.tap(12) == .correct)
        #expect(challenge.tap(31) == .correct)
        #expect(challenge.tap(40) == .correct)
        #expect(challenge.tap(77) == .solved)
    }

    @Test func aWrongTapStartsOver() {
        var challenge = WakeChallenge(numbers: [40, 12, 77, 31])
        _ = challenge.tap(12)
        #expect(challenge.tap(77) == .wrong)
        #expect(challenge.tapped.isEmpty)
        #expect(challenge.numbers != [40, 12, 77, 31])
    }

    @Test func newNumbersAreDifferentAndNotInOrder() {
        for _ in 0..<200 {
            let numbers = WakeChallenge().numbers
            #expect(Set(numbers).count == WakeChallenge.count)
            #expect(numbers != numbers.sorted())
        }
    }
}
