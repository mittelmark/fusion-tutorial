#include <stdio.h>
#include <glib.h>
#include "xlist.h"

int main (int argc, char * argv[]) {
    int values[] = {1,2,3,4};
    GArray *x = g_array_new(FALSE, FALSE, sizeof(int));
    for (int i = 0; i < 4; i++) {
        int value = values[i];
        g_array_append_val(x, value);
    }
    XList *xl = XList_New();
    GArray *y = XList_AddValue(xl, x, 2);
    for (unsigned int i = 0; i < y->len; i++) {
        printf("%d\n", g_array_index(y, int, i));
    }
    g_array_free(x, TRUE);
    g_array_free(y, TRUE);
    XList_Delete(xl);
    return(0);
}
