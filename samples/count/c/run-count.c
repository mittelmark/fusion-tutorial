#include <stdio.h>
#include "count.h"

int main (int argc, char * argv[]) {
    Count *c = Count_New();;
    Count_PrintList(c);
    return(0);
}

