#include <stdio.h>
#include <stdbool.h>
#include <math.h>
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
    /* List<bool> is a GArray of 1-byte bools - glib's 4-byte gboolean
       would silently misalign the reads below */
    bool flags[] = {true, false, true, true};
    GArray *b = g_array_new(FALSE, FALSE, sizeof(bool));
    for (int i = 0; i < 4; i++) {
        bool value = flags[i];
        g_array_append_val(b, value);
    }
    GArray *idx = XList_Which(xl, b);
    for (unsigned int i = 0; i < idx->len; i++) {
        printf("%d\n", g_array_index(idx, int, i));
    }
    g_array_free(b, TRUE);
    g_array_free(idx, TRUE);
    /* NAN (missing value) - Mean skips it, CountMissing counts it */
    double xs[] = {1.0, NAN, 4.0};
    GArray *d = g_array_new(FALSE, FALSE, sizeof(double));
    for (int i = 0; i < 3; i++) {
        double value = xs[i];
        g_array_append_val(d, value);
    }
    printf("%g\n", XList_Mean(xl, d));
    printf("%d\n", XList_CountMissing(xl, d));
    g_array_free(d, TRUE);
    XList_Delete(xl);
    return(0);
}
