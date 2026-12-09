#include <cmath>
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

    std::queue<int> iq;
    for (int value : {1,2,3,4}) {
        iq.push(value);
    }
    std::cout << gq.sumInt(&iq) << std::endl;

    std::queue<bool> bq;
    for (bool value : {true, false, true, true}) {
        bq.push(value);
    }
    std::cout << gq.countTrue(&bq) << std::endl;

    // NAN (missing value) - meanDouble skips it, like R's mean(xs, na.rm = TRUE)
    std::queue<double> dq;
    double xs[] = {1.0, NAN, 4.0};
    for (double value : xs) {
        dq.push(value);
    }
    std::cout << gq.meanDouble(&dq) << std::endl;
    return(0);
}
