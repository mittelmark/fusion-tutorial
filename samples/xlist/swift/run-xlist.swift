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
        let flags = [true, false, true, true];
        let idx = xl.which(flags);
        for e in idx {
            print(e)
        }
        // Double.nan (missing value) - mean skips it, countMissing counts it
        let xs = [1.0, Double.nan, 4.0];
        print(xl.mean(xs));
        print(xl.countMissing(xs))
    }
}
