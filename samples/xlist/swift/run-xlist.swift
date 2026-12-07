// The Swift Programming Language
// https://docs.swift.org/swift-book

@main
struct RunXList {
    static func main() {
        let xl = XList();
        let y = xl.addValue([1,2,3,4], 2);
        for e in y {
            print(e)
        }
    }
}
