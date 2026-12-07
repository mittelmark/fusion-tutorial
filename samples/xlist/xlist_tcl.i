/* Typemaps: Tcl list <-> GArray of int / bool / double
   (the conversion is chosen by parameter name, see the comment in xlist.i) */

%{
#include <stdlib.h>
/* Tcl_Size is available since Tcl 8.7, Tcl_ListObjGetElements takes
   a Tcl_Size* there and an int* in Tcl 8.6 */
#if TCL_MAJOR_VERSION > 8
typedef Tcl_Size xlist_size_t;
#else
typedef int xlist_size_t;
#endif
%}

/* Tcl list -> GArray of int */
%typemap(in) GArray *x {
    /* note: the wrapper already has parameters called objc and objv,
       so the local names must not shadow them */
    xlist_size_t nelem = 0;
    Tcl_Obj **elems = NULL;
    if (Tcl_ListObjGetElements(NULL, $input, &nelem, &elems) != TCL_OK) {
        SWIG_exception_fail(SWIG_TypeError, "Expected a list of integers");
    }
    $1 = g_array_new(FALSE, FALSE, sizeof(int));
    for (xlist_size_t i = 0; i < nelem; i++) {
        int value = 0;
        /* on error the freearg typemap below frees $1 */
        if (Tcl_GetIntFromObj(NULL, elems[i], &value) != TCL_OK) {
            SWIG_exception_fail(SWIG_TypeError, "List element is not an integer");
        }
        g_array_append_val($1, value);
    }
}

/* Tcl list of booleans -> GArray of bool (1 byte, not glib's gboolean)
   Tcl_GetBooleanFromObj accepts 0/1, true/false, yes/no, on/off */
%typemap(in) GArray *flags {
    xlist_size_t nelem = 0;
    Tcl_Obj **elems = NULL;
    if (Tcl_ListObjGetElements(NULL, $input, &nelem, &elems) != TCL_OK) {
        SWIG_exception_fail(SWIG_TypeError, "Expected a list of booleans");
    }
    $1 = g_array_new(FALSE, FALSE, sizeof(bool));
    for (xlist_size_t i = 0; i < nelem; i++) {
        int bvalue = 0;
        /* on error the freearg typemap below frees $1 */
        if (Tcl_GetBooleanFromObj(NULL, elems[i], &bvalue) != TCL_OK) {
            SWIG_exception_fail(SWIG_TypeError, "List element is not a boolean");
        }
        bool value = (bvalue != 0);
        g_array_append_val($1, value);
    }
}

/* Tcl list of numbers -> GArray of double.
   Tcl 9 refuses NaN in every form (expr {0.0/0.0} raises "domain error"
   and Tcl_GetDoubleFromObj rejects "NaN" as well), so a failed conversion
   is retried with strtod() on the string representation - that parses
   "NaN"/"nan" fine and still rejects a non-numeric string. */
%typemap(in) GArray *xs {
    xlist_size_t nelem = 0;
    Tcl_Obj **elems = NULL;
    if (Tcl_ListObjGetElements(NULL, $input, &nelem, &elems) != TCL_OK) {
        SWIG_exception_fail(SWIG_TypeError, "Expected a list of numbers");
    }
    $1 = g_array_new(FALSE, FALSE, sizeof(double));
    for (xlist_size_t i = 0; i < nelem; i++) {
        double value = 0.0;
        /* on error the freearg typemap below frees $1 */
        if (Tcl_GetDoubleFromObj(NULL, elems[i], &value) != TCL_OK) {
            xlist_size_t length = 0;
            const char *text = Tcl_GetStringFromObj(elems[i], &length);
            char *end = NULL;
            value = strtod(text, &end);
            if (end == text || *end != '\0') {
                SWIG_exception_fail(SWIG_TypeError, "List element is not a number");
            }
        }
        g_array_append_val($1, value);
    }
}

/* the GArray created above is only borrowed for the call */
%typemap(freearg) GArray *x, GArray *flags, GArray *xs {
    if ($1) g_array_free($1, TRUE);
}

/* GArray of int -> Tcl list (out typemaps cannot be scoped, see xlist.i) */
%typemap(out) GArray * {
    Tcl_Obj *resultList = Tcl_NewListObj(0, NULL);
    for (unsigned int i = 0; i < $1->len; i++) {
        Tcl_ListObjAppendElement(interp, resultList,
                                 Tcl_NewIntObj(g_array_index($1, int, i)));
    }
    Tcl_SetObjResult(interp, resultList);
    if ($1) g_array_free($1, TRUE);
}
