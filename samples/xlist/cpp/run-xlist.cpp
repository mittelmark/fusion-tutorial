#include <cmath>
#include <iostream>
#include <vector>
#include "xlist.hpp"

int main (int argc, char * argv[]) {
    std::vector<int> values = {1,2,3,4};
    XList xl;
    std::vector<int> y = xl.addValue(&values, 2);
    for (int e : y) {
        std::cout << e << std::endl;
    }
    std::vector<bool> flags = {true, false, true, true};
    std::vector<int> idx = xl.which(&flags);
    for (int e : idx) {
        std::cout << e << std::endl;
    }
    // NAN (missing value) - mean skips it, countMissing counts it
    std::vector<double> xs = {1.0, NAN, 4.0};
    std::cout << xl.mean(&xs) << std::endl;
    std::cout << xl.countMissing(&xs) << std::endl;
    return(0);
}
