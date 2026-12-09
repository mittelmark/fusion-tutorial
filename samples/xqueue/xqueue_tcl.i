/* Typemaps: Tcl list <-> XQueue of string / int / bool / double elements
   (the conversion is chosen by parameter name, see the comment in xqueue.i) */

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

/* Tcl list -> XQueue of GINT_TO_POINTER-boxed ints */
%typemap(in) GQueue *iq {
    /* note: the wrapper already has parameters called objc and objv,
       so the local names must not shadow them */
    xqueue_size_t nelem = 0;
    Tcl_Obj **elems = NULL;
    if (Tcl_ListObjGetElements(NULL, $input, &nelem, &elems) != TCL_OK) {
        SWIG_exception_fail(SWIG_TypeError, "Expected a list of integers");
    }
    $1 = g_queue_new();
    for (xqueue_size_t i = 0; i < nelem; i++) {
        int value = 0;
        /* on error the freearg typemap below frees $1 */
        if (Tcl_GetIntFromObj(NULL, elems[i], &value) != TCL_OK) {
            SWIG_exception_fail(SWIG_TypeError, "List element is not an integer");
        }
        g_queue_push_tail($1, GINT_TO_POINTER(value));
    }
}

/* Tcl list -> XQueue of boxed booleans - false is a NULL pointer, because
   CountTrue casts the popped pointer straight to bool.
   Tcl_GetBooleanFromObj accepts 0/1, true/false, yes/no, on/off */
%typemap(in) GQueue *bq {
    xqueue_size_t nelem = 0;
    Tcl_Obj **elems = NULL;
    if (Tcl_ListObjGetElements(NULL, $input, &nelem, &elems) != TCL_OK) {
        SWIG_exception_fail(SWIG_TypeError, "Expected a list of booleans");
    }
    $1 = g_queue_new();
    for (xqueue_size_t i = 0; i < nelem; i++) {
        int bvalue = 0;
        /* on error the freearg typemap below frees $1 */
        if (Tcl_GetBooleanFromObj(NULL, elems[i], &bvalue) != TCL_OK) {
            SWIG_exception_fail(SWIG_TypeError, "List element is not a boolean");
        }
        g_queue_push_tail($1, GINT_TO_POINTER(bvalue ? 1 : 0));
    }
}

/* Tcl list -> XQueue of union-punned doubles.
   Tcl 9 refuses NaN in every form (expr {0.0/0.0} raises "domain error"
   and Tcl_GetDoubleFromObj rejects "NaN" as well), so a failed conversion
   is retried with strtod() on the string representation - that parses
   "NaN"/"nan" fine and still rejects a non-numeric string. MeanDouble
   skips the NaN, like R's mean(xs, na.rm = TRUE). */
%typemap(in) GQueue *dq {
    xqueue_size_t nelem = 0;
    Tcl_Obj **elems = NULL;
    if (Tcl_ListObjGetElements(NULL, $input, &nelem, &elems) != TCL_OK) {
        SWIG_exception_fail(SWIG_TypeError, "Expected a list of numbers");
    }
    $1 = g_queue_new();
    for (xqueue_size_t i = 0; i < nelem; i++) {
        double value = 0.0;
        /* on error the freearg typemap below frees $1 */
        if (Tcl_GetDoubleFromObj(NULL, elems[i], &value) != TCL_OK) {
            xqueue_size_t length = 0;
            const char *text = Tcl_GetStringFromObj(elems[i], &length);
            char *end = NULL;
            value = strtod(text, &end);
            if (end == text || *end != '\0') {
                SWIG_exception_fail(SWIG_TypeError, "List element is not a number");
            }
        }
        g_queue_push_tail($1, xqueue_box_double(value));
    }
}

/* the GQueue created above owns its char* elements */
%typemap(freearg) GQueue *q {
    if ($1) g_queue_free_full($1, g_free);
}

/* the numeric queues hold boxed values only - free the structure, not the
   elements (they were never allocated) */
%typemap(freearg) GQueue *iq, GQueue *bq, GQueue *dq {
    if ($1) g_queue_free($1);
}

/* const char * -> Tcl string. The pointer points into the input queue
   (Front borrows it), so copy it into a Tcl_Obj - do NOT free it.
   Tcl_NewStringDup is not part of the Tcl 9 public API, Tcl_NewStringObj
   works in 8.6 and 9 alike. */
%typemap(out) const char * {
    Tcl_SetObjResult(interp, Tcl_NewStringObj($1, -1));
}
