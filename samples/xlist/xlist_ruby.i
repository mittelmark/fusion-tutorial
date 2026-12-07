/* Typemaps: Ruby array <-> GArray of int / bool / double
   (the conversion is chosen by parameter name, see the comment in xlist.i) */

/* Ruby array -> GArray of int */
%typemap(in) GArray *x {
    if (!RB_TYPE_P($input, T_ARRAY)) {
        SWIG_exception_fail(SWIG_TypeError, "Expected an array of integers");
    }
    $1 = g_array_new(FALSE, FALSE, sizeof(int));
    {
        long n = RARRAY_LEN($input);
        for (long i = 0; i < n; i++) {
            VALUE elem = RARRAY_AREF($input, i);
            /* on error the freearg typemap below frees $1 */
            if (!RB_INTEGER_TYPE_P(elem)) {
                SWIG_exception_fail(SWIG_TypeError, "List element is not an integer");
            }
            int value = NUM2INT(elem);
            g_array_append_val($1, value);
        }
    }
}

/* Ruby array -> GArray of bool (1 byte, not glib's gboolean) */
%typemap(in) GArray *flags {
    if (!RB_TYPE_P($input, T_ARRAY)) {
        SWIG_exception_fail(SWIG_TypeError, "Expected an array of booleans");
    }
    $1 = g_array_new(FALSE, FALSE, sizeof(bool));
    {
        long n = RARRAY_LEN($input);
        for (long i = 0; i < n; i++) {
            VALUE elem = RARRAY_AREF($input, i);
            /* on error the freearg typemap below frees $1 */
            if (!RB_TYPE_P(elem, T_TRUE) && !RB_TYPE_P(elem, T_FALSE)) {
                SWIG_exception_fail(SWIG_TypeError, "List element is not a boolean");
            }
            bool value = (elem == Qtrue);
            g_array_append_val($1, value);
        }
    }
}

/* Ruby array -> GArray of double */
%typemap(in) GArray *xs {
    if (!RB_TYPE_P($input, T_ARRAY)) {
        SWIG_exception_fail(SWIG_TypeError, "Expected an array of numbers");
    }
    $1 = g_array_new(FALSE, FALSE, sizeof(double));
    {
        long n = RARRAY_LEN($input);
        for (long i = 0; i < n; i++) {
            VALUE elem = RARRAY_AREF($input, i);
            /* the type check keeps NUM2DBL from raising, which would
               skip the freearg typemap below */
            if (!RB_INTEGER_TYPE_P(elem) && !RB_TYPE_P(elem, T_FLOAT)) {
                SWIG_exception_fail(SWIG_TypeError, "List element is not a number");
            }
            double value = NUM2DBL(elem);
            g_array_append_val($1, value);
        }
    }
}

/* the GArray created above is only borrowed for the call */
%typemap(freearg) GArray *x, GArray *flags, GArray *xs {
    if ($1) g_array_free($1, TRUE);
}

/* GArray of int -> Ruby array (out typemaps cannot be scoped) */
%typemap(out) GArray * {
    vresult = rb_ary_new_capa((long) $1->len);
    for (unsigned int i = 0; i < $1->len; i++) {
        rb_ary_push(vresult, INT2NUM(g_array_index($1, int, i)));
    }
    if ($1) g_array_free($1, TRUE);
}
