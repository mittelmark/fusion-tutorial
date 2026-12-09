// The Swift Programming Language
// https://docs.swift.org/swift-book

@main
struct RunGQueue {
    static func main() {
        let gq = XQueue();
        let q = ["the", "quick", "brown", "fox"];
        print(gq.countWords(q));
        print(gq.front(q));

        // Queue<int> maps to [Int32] in the Swift backend
        let iq: [Int32] = [1, 2, 3, 4];
        print(gq.sumInt(iq));
        let bq = [true, false, true, true];
        print(gq.countTrue(bq));
        // Double.nan (missing value) - meanDouble skips it
        let dq = [1.0, Double.nan, 4.0];
        print(gq.meanDouble(dq));
    }
}
