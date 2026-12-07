module main;
import std.stdio;
import std.container.dlist;
import gqueue;

void main() {
    auto gq = new GQueue();
    auto q = new DList!string;
    q.insertBack("the");
    q.insertBack("quick");
    q.insertBack("brown");
    q.insertBack("fox");
    writeln(gq.countWords(q));
    writeln(gq.front(q));
}
