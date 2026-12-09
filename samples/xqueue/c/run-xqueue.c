#include <stdio.h>
#include <stdbool.h>
#include <math.h>
#include <glib.h>
#include "xqueue.h"

int main (int argc, char * argv[]) {
    /* Queue<string> is a GLib GQueue of char* (the elements are owned) */
    GQueue *q = g_queue_new();
    g_queue_push_tail(q, g_strdup("the"));
    g_queue_push_tail(q, g_strdup("quick"));
    g_queue_push_tail(q, g_strdup("brown"));
    g_queue_push_tail(q, g_strdup("fox"));
    XQueue *xq = XQueue_New();
    printf("%d\n", XQueue_CountWords(xq, q));
    printf("%s\n", XQueue_Front(xq, q));
    g_queue_free_full(q, g_free);

    /* Queue<int> - the elements are boxed with GINT_TO_POINTER */
    GQueue *iq = g_queue_new();
    int values[] = {1,2,3,4};
    for (int i = 0; i < 4; i++) {
        g_queue_push_tail(iq, GINT_TO_POINTER(values[i]));
    }
    printf("%d\n", XQueue_SumInt(xq, iq));
    g_queue_free(iq);

    /* Queue<bool> - false is a NULL pointer, CountTrue casts the popped
       pointer straight to bool */
    GQueue *bq = g_queue_new();
    bool flags[] = {true, false, true, true};
    for (int i = 0; i < 4; i++) {
        g_queue_push_tail(bq, GINT_TO_POINTER(flags[i] ? 1 : 0));
    }
    printf("%d\n", XQueue_CountTrue(xq, bq));
    g_queue_free(bq);

    /* Queue<double> - boxed with the same union punning the generated
       code reads back with (see BUG.md); NAN is a missing value, the
       mean skips it like R's mean(xs, na.rm = TRUE) */
    GQueue *dq = g_queue_new();
    double xs[] = {1.0, NAN, 4.0};
    for (int i = 0; i < 3; i++) {
        union { double f; gpointer p; } u;
        u.p = NULL;
        u.f = xs[i];
        g_queue_push_tail(dq, u.p);
    }
    printf("%g\n", XQueue_MeanDouble(xq, dq));
    g_queue_free(dq);

    XQueue_Delete(xq);
    return(0);
}
