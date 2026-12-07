/* Typemaps: Tcl list <-> GArray of int */

%{
/* Tcl_Size is available since Tcl 8.7, Tcl_ListObjGetElements takes
   a Tcl_Size* there and an int* in Tcl 8.6 */
#if TCL_MAJOR_VERSION > 8
typedef Tcl_Size xlist_size_t;
#else
typedef int xlist_size_t;
#endif
%}

/* Tcl list -> GArray of int */
%typemap(in) GArray * {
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

/* the GArray created above is only borrowed for the call */
%typemap(freearg) GArray * {
    if ($1) g_array_free($1, TRUE);
}

/* GArray of int -> Tcl list */
%typemap(out) GArray * {
    Tcl_Obj *resultList = Tcl_NewListObj(0, NULL);
    for (unsigned int i = 0; i < $1->len; i++) {
        Tcl_ListObjAppendElement(interp, resultList,
                                 Tcl_NewIntObj(g_array_index($1, int, i)));
    }
    Tcl_SetObjResult(interp, resultList);
    if ($1) g_array_free($1, TRUE);
}
