/// Tap four numbers from smallest to largest. Easy when awake, hard to do by accident.
struct WakeChallenge: Equatable {
    enum Result {
        case correct, wrong, solved
    }

    static let count = 4
    private(set) var numbers: [Int]
    private(set) var tapped: [Int] = []

    init() {
        numbers = Self.newNumbers()
    }

    init(numbers: [Int]) {
        self.numbers = numbers
    }

    /// A wrong tap starts over with new numbers, so guessing does not work.
    mutating func tap(_ number: Int) -> Result {
        guard !tapped.contains(number) else { return .correct }
        guard number == numbers.filter({ !tapped.contains($0) }).min() else {
            numbers = Self.newNumbers()
            tapped = []
            return .wrong
        }
        tapped.append(number)
        return tapped.count == numbers.count ? .solved : .correct
    }

    private static func newNumbers() -> [Int] {
        var numbers = Array((10...99).shuffled().prefix(count))
        // Already in order would be too easy.
        while numbers == numbers.sorted() { numbers.shuffle() }
        return numbers
    }
}
