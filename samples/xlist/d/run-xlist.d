module main;
import std.stdio;
import std.container.array;
import xlist;

void main() {
    auto xl = new XList();
    auto v = Array!int(1,2,3,4);
    auto y = xl.addValue(&v, 2);
    foreach (e; y.data) {
        writeln(e);
    }
    auto flags = Array!bool(true, false, true, true);
    auto idx = xl.which(&flags);
    foreach (e; idx.data) {
        writeln(e);
    }
    // double.nan (missing value) - mean skips it, countMissing counts it
    auto xs = Array!double(1.0, double.nan, 4.0);
    writeln(xl.mean(&xs));
    writeln(xl.countMissing(&xs));
}
