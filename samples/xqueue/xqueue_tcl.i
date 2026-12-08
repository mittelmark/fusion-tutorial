/* Typemaps: Tcl list <-> XQueue of char*
   (the queue is a Queue<string>; see the comment in xqueue.i) */

%{
#include <stdlib.h>
/* Tcl_Size is available since Tcl 8.7, Tcl_ListObjGetElements takes
   a Tcl_Size* there and an int* in Tcl 8.6 */
#if TCL_MAJOR_VERSION > 8
typedef Tcl_Size xqueue_size_t;
#else
typedef int xqueue_size_t;
#endif
%}

/* Tcl list -> XQueue of char* (elements are g_strdup'd, owned) */
%typemap(in) GQueue *q {
    xqueue_size_t nelem = 0;
    Tcl_Obj **elems = NULL;
    if (Tcl_ListObjGetElements(NULL, $input, &nelem, &elems) != TCL_OK) {
        SWIG_exception_fail(SWIG_TypeError, "Expected a list of strings");
    }
    $1 = g_queue_new();
    for (xqueue_size_t i = 0; i < nelem; i++) {
        const char *s = Tcl_GetString(elems[i]);
        g_queue_push_tail($1, g_strdup(s));
    }
}

/* the GQueue created above owns its char* elements */
%typemap(freearg) GQueue *q {
    if ($1) g_queue_free_full($1, g_free);
}

/* const char * -> Tcl string. The pointer points into the input queue
   (Front borrows it), so copy it into a Tcl_Obj - do NOT free it.
   Tcl_NewStringDup is not part of the Tcl 9 public API, Tcl_NewStringObj
   works in 8.6 and 9 alike. */
%typemap(out) const char * {
    Tcl_SetObjResult(interp, Tcl_NewStringObj($1, -1));
}
