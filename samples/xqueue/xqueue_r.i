/* Typemaps: R vector <-> XQueue of string / int / bool / double elements
   (the conversion is chosen by parameter name, see the comment in xqueue.i) */

%{
#include <Rdefines.h>
%}

/* R character vector -> XQueue of char* (elements are g_strdup'd, owned) */
%typemap(in) GQueue *q {
    if (TYPEOF($input) != STRSXP) {
        SWIG_exception_fail(SWIG_TypeError, "Expected a character vector");
    }
    $1 = g_queue_new();
    {
        R_xlen_t n = XLENGTH($input);
        for (R_xlen_t i = 0; i < n; i++) {
            g_queue_push_tail($1, g_strdup(CHAR(STRING_ELT($input, i))));
        }
    }
}

/* R numeric vector -> XQueue of GINT_TO_POINTER-boxed ints */
%typemap(in) GQueue *iq {
    if (TYPEOF($input) != INTSXP && TYPEOF($input) != REALSXP) {
        SWIG_exception_fail(SWIG_TypeError, "Expected a numeric vector of integers");
    }
    $1 = g_queue_new();
    {
        R_xlen_t n = XLENGTH($input);
        for (R_xlen_t i = 0; i < n; i++) {
            int value;
            if (TYPEOF($input) == INTSXP) {
                int iv = INTEGER($input)[i];
                /* NA_INTEGER is INT_MIN - a missing value, which has no
                   Queue<int> counterpart, so it must not pass silently */
                if (iv == NA_INTEGER) {
                    SWIG_exception_fail(SWIG_TypeError, "Missing value (NA) is not an integer");
                }
                value = iv;
            } else {
                double d = REAL($input)[i];
                /* on error the freearg typemap below frees $1 */
                if (ISNAN(d)) {
                    SWIG_exception_fail(SWIG_TypeError, "Missing value (NA) is not an integer");
                }
                value = (int) d;
            }
            g_queue_push_tail($1, GINT_TO_POINTER(value));
        }
    }
}

/* R logical vector -> XQueue of boxed booleans - false is a NULL pointer,
   because CountTrue casts the popped pointer straight to bool */
%typemap(in) GQueue *bq {
    if (TYPEOF($input) != LGLSXP) {
        SWIG_exception_fail(SWIG_TypeError, "Expected a logical vector");
    }
    $1 = g_queue_new();
    {
        R_xlen_t n = XLENGTH($input);
        for (R_xlen_t i = 0; i < n; i++) {
            int value = (LOGICAL($input)[i] == TRUE) ? 1 : 0;
            g_queue_push_tail($1, GINT_TO_POINTER(value));
        }
    }
}

/* R numeric vector -> XQueue of union-punned doubles.
   NA_real_ and NaN have the same bit pattern - both are missing values
   here; MeanDouble skips them na.rm-style */
%typemap(in) GQueue *dq {
    if (TYPEOF($input) != INTSXP && TYPEOF($input) != REALSXP) {
        SWIG_exception_fail(SWIG_TypeError, "Expected a numeric vector");
    }
    $1 = g_queue_new();
    {
        R_xlen_t n = XLENGTH($input);
        for (R_xlen_t i = 0; i < n; i++) {
            double value;
            if (TYPEOF($input) == REALSXP) {
                value = REAL($input)[i];
            } else {
                int iv = INTEGER($input)[i];
                /* NA in an integer vector is a missing value too */
                value = (iv == NA_INTEGER) ? NA_REAL : (double) iv;
            }
            g_queue_push_tail($1, xqueue_box_double(value));
        }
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

/* const char * -> R character scalar. The pointer points into the input
   queue (Front borrows it), so copy it - do NOT free it. */
%typemap(out) const char * {
    r_ans = Rf_mkString($1);
}

/* otherwise the R backend would wrap a string in a reference object */
%typemap("rtype") const char * "character"
%typemap(scoerceout) const char * %{ %}
