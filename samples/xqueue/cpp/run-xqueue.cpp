#include <iostream>
#include <queue>
#include <string>
#include "xqueue.hpp"

int main (int argc, char * argv[]) {
    std::queue<std::string_view> q;
    // the native string literals keep the queue's elements valid
    static const char *words[] = {"the", "quick", "brown", "fox"};
    for (const char *w : words) {
        q.push(w);
    }
    XQueue gq;
    std::cout << gq.countWords(&q) << std::endl;
    std::cout << gq.front(&q) << std::endl;
    return(0);
}
