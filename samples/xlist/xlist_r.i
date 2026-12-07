/* Typemaps: R vector <-> GArray of int / bool / double
   (the conversion is chosen by parameter name, see the comment in xlist.i) */

%{
#include <Rdefines.h>
%}

/* R numeric vector -> GArray of int */
%typemap(in) GArray *x {
    if (TYPEOF($input) != INTSXP && TYPEOF($input) != REALSXP) {
        SWIG_exception_fail(SWIG_TypeError, "Expected a numeric vector of integers");
    }
    $1 = g_array_new(FALSE, FALSE, sizeof(int));
    {
        R_xlen_t n = XLENGTH($input);
        for (R_xlen_t i = 0; i < n; i++) {
            int value;
            if (TYPEOF($input) == INTSXP) {
                int iv = INTEGER($input)[i];
                /* NA_INTEGER is INT_MIN - a missing value, which has no
                   List<int> counterpart, so it must not pass silently */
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
            g_array_append_val($1, value);
        }
    }
}

/* R logical vector -> GArray of bool (1 byte, not glib's gboolean) */
%typemap(in) GArray *flags {
    if (TYPEOF($input) != LGLSXP) {
        SWIG_exception_fail(SWIG_TypeError, "Expected a logical vector");
    }
    $1 = g_array_new(FALSE, FALSE, sizeof(bool));
    {
        R_xlen_t n = XLENGTH($input);
        for (R_xlen_t i = 0; i < n; i++) {
            /* NA_LOGICAL != TRUE counts as false for now - NA
               handling comes later (like the 1-based indices) */
            bool value = LOGICAL($input)[i] == TRUE;
            g_array_append_val($1, value);
        }
    }
}

/* R numeric vector -> GArray of double */
%typemap(in) GArray *xs {
    if (TYPEOF($input) != INTSXP && TYPEOF($input) != REALSXP) {
        SWIG_exception_fail(SWIG_TypeError, "Expected a numeric vector");
    }
    $1 = g_array_new(FALSE, FALSE, sizeof(double));
    {
        R_xlen_t n = XLENGTH($input);
        for (R_xlen_t i = 0; i < n; i++) {
            double value;
            if (TYPEOF($input) == REALSXP) {
                /* NA_real_ and NaN have the same bit pattern - both are
                   missing values here; XList.Mean skips them na.rm-style */
                value = REAL($input)[i];
            } else {
                int iv = INTEGER($input)[i];
                /* NA in an integer vector is a missing value too */
                value = (iv == NA_INTEGER) ? NA_REAL : (double) iv;
            }
            g_array_append_val($1, value);
        }
    }
}

/* the GArray created above is only borrowed for the call */
%typemap(freearg) GArray *x, GArray *flags, GArray *xs {
    if ($1) g_array_free($1, TRUE);
}

/* GArray of int -> R integer vector (out typemaps cannot be scoped) */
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
