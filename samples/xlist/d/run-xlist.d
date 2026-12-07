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
}
