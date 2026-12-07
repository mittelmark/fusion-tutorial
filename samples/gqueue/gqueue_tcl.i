/* Typemaps: Tcl list <-> GQueue of char*
   (the queue is a Queue<string>; see the comment in gqueue.i) */

/* Tcl list -> GQueue of char* (elements are g_strdup'd, owned) */
%typemap(in) GQueue *q {
    int nelem = 0;
    Tcl_Obj **elems = NULL;
    if (Tcl_ListObjGetElements(NULL, $input, &nelem, &elems) != TCL_OK) {
        SWIG_exception_fail(SWIG_TypeError, "Expected a list of strings");
    }
    $1 = g_queue_new();
    for (int i = 0; i < nelem; i++) {
        const char *s = Tcl_GetString(elems[i]);
        $1 = g_queue_push_tail($1, g_strdup(s));
    }
}

/* the GQueue created above owns its char* elements */
%typemap(freearg) GQueue *q {
    if ($1) g_queue_free_full($1, g_free);
}

/* const char * -> Tcl string. The pointer points into the input queue
   (Front borrows it), so copy it - do NOT free it. */
%typemap(out) const char * {
    Tcl_SetObjResult(interp, Tcl_NewStringDup($1));
}
