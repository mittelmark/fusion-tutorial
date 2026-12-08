// The Swift Programming Language
// https://docs.swift.org/swift-book

@main
struct RunGQueue {
    static func main() {
        let gq = XQueue();
        let q = ["the", "quick", "brown", "fox"];
        print(gq.countWords(q));
        print(gq.front(q));
    }
}
