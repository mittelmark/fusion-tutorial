/* Typemaps: R numeric vector <-> GArray of int */

%{
#include <Rdefines.h>
%}

/* R numeric vector -> GArray of int */
%typemap(in) GArray * {
    if (TYPEOF($input) != INTSXP && TYPEOF($input) != REALSXP) {
        SWIG_exception_fail(SWIG_TypeError, "Expected a numeric vector of integers");
    }
    $1 = g_array_new(FALSE, FALSE, sizeof(int));
    {
        R_xlen_t n = XLENGTH($input);
        for (R_xlen_t i = 0; i < n; i++) {
            int value;
            if (TYPEOF($input) == INTSXP) {
                value = INTEGER($input)[i];
            } else {
                double d = REAL($input)[i];
                /* on error the freearg typemap below frees $1 */
                if (ISNAN(d)) {
                    SWIG_exception_fail(SWIG_TypeError, "List element is not a number");
                }
                value = (int) d;
            }
            g_array_append_val($1, value);
        }
    }
}

/* the GArray created above is only borrowed for the call */
%typemap(freearg) GArray * {
    if ($1) g_array_free($1, TRUE);
}

/* GArray of int -> R integer vector */
%typemap(out) GArray * {
    r_ans = Rf_allocVector(INTSXP, $1->len);
    for (unsigned int i = 0; i < $1->len; i++) {
        INTEGER(r_ans)[i] = g_array_index($1, int, i);
    }
    if ($1) g_array_free($1, TRUE);
}

/* SWIG's R backend would otherwise wrap the return value in an
   "_p__GArray" reference object - declare it as a plain integer vector
   instead so the R function returns what the out typemap above produced */
%typemap("rtype") GArray * "integer"
%typemap(scoerceout) GArray * %{ %}
