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
}
