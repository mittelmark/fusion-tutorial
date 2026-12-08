#include <stdio.h>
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
    XQueue_Delete(xq);
    return(0);
}
