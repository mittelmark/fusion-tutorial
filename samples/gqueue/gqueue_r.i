/* Typemaps: R character vector <-> GQueue of char*
   (the queue is a Queue<string>; see the comment in gqueue.i) */

%{
#include <Rdefines.h>
%}

/* R character vector -> GQueue of char* (elements are g_strdup'd, owned) */
%typemap(in) GQueue *q {
    if (TYPEOF($input) != STRSXP) {
        SWIG_exception_fail(SWIG_TypeError, "Expected a character vector");
    }
    $1 = g_queue_new();
    {
        R_xlen_t n = XLENGTH($input);
        for (R_xlen_t i = 0; i < n; i++) {
            $1 = g_queue_push_tail($1, g_strdup(CHAR(STRING_ELT($input, i))));
        }
    }
}

/* the GQueue created above owns its char* elements */
%typemap(freearg) GQueue *q {
    if ($1) g_queue_free_full($1, g_free);
}

/* const char * -> R character scalar. The pointer points into the input
   queue (Front borrows it), so copy it - do NOT free it. */
%typemap(out) const char * {
    r_ans = Rf_mkString($1);
}

/* otherwise the R backend would wrap a string in a reference object */
%typemap("rtype") const char * "character"
%typemap(scoerceout) const char * %{ %}
