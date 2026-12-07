/* Typemaps: Ruby array <-> GArray of int */

/* Ruby array -> GArray of int */
%typemap(in) GArray * {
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

/* the GArray created above is only borrowed for the call */
%typemap(freearg) GArray * {
    if ($1) g_array_free($1, TRUE);
}

/* GArray of int -> Ruby array */
%typemap(out) GArray * {
    vresult = rb_ary_new_capa((long) $1->len);
    for (unsigned int i = 0; i < $1->len; i++) {
        rb_ary_push(vresult, INT2NUM(g_array_index($1, int, i)));
    }
    if ($1) g_array_free($1, TRUE);
}
