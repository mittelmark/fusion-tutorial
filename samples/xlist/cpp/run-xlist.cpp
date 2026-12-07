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
    return(0);
}
