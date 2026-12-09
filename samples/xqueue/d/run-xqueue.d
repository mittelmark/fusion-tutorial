module main;
import std.stdio;
import std.container.dlist;
import xqueue;

void main() {
    auto gq = new XQueue();
    auto q = new DList!string;
    q.insertBack("the");
    q.insertBack("quick");
    q.insertBack("brown");
    q.insertBack("fox");
    writeln(gq.countWords(q));
    writeln(gq.front(q));

    auto iq = new DList!int;
    foreach (value; [1,2,3,4]) iq.insertBack(value);
    writeln(gq.sumInt(iq));

    auto bq = new DList!bool;
    foreach (value; [true, false, true, true]) bq.insertBack(value);
    writeln(gq.countTrue(bq));

    // double.nan (missing value) - meanDouble skips it
    auto dq = new DList!double;
    foreach (value; [1.0, double.nan, 4.0]) dq.insertBack(value);
    writeln(gq.meanDouble(dq));
}
