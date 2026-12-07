/* Typemaps: Octave vector <-> GArray of int / bool / double
   (the conversion is chosen by parameter name, see the comment in xlist.i) */

/* Octave numeric vector -> GArray of int */
%typemap(in) GArray *x {
    octave_value ov = $input;
    if (!ov.isreal() || !ov.isnumeric()) {
        SWIG_exception_fail(SWIG_TypeError, "Expected a numeric vector of integers");
    }
    Matrix m = ov.matrix_value();
    octave_idx_type n = m.numel();
    $1 = g_array_new(FALSE, FALSE, sizeof(int));
    for (octave_idx_type i = 0; i < n; i++) {
        /* on error the freearg typemap below frees $1 */
        if (std::isnan(m(i))) {
            SWIG_exception_fail(SWIG_TypeError, "List element is not a number");
        }
        int value = (int) m(i);
        g_array_append_val($1, value);
    }
}

/* Octave logical or numeric vector -> GArray of bool (1 byte, not glib's
   gboolean) - logical([1 0 1 1]) as well as plain [1 0 1 1] is accepted,
   non-zero means true like in Octave's find() */
%typemap(in) GArray *flags {
    octave_value ov = $input;
    if (!ov.isreal() || !(ov.isnumeric() || ov.islogical())) {
        SWIG_exception_fail(SWIG_TypeError, "Expected a logical vector of booleans");
    }
    Matrix m = ov.matrix_value();
    octave_idx_type n = m.numel();
    $1 = g_array_new(FALSE, FALSE, sizeof(bool));
    for (octave_idx_type i = 0; i < n; i++) {
        /* on error the freearg typemap below frees $1 */
        if (std::isnan(m(i))) {
            SWIG_exception_fail(SWIG_TypeError, "List element is not a boolean");
        }
        bool value = (m(i) != 0.0);
        g_array_append_val($1, value);
    }
}

/* Octave numeric vector -> GArray of double */
%typemap(in) GArray *xs {
    octave_value ov = $input;
    if (!ov.isreal() || !ov.isnumeric()) {
        SWIG_exception_fail(SWIG_TypeError, "Expected a numeric vector");
    }
    Matrix m = ov.matrix_value();
    octave_idx_type n = m.numel();
    $1 = g_array_new(FALSE, FALSE, sizeof(double));
    for (octave_idx_type i = 0; i < n; i++) {
        double value = m(i);
        /* NaN is a valid missing value, it passes through untouched */
        g_array_append_val($1, value);
    }
}

/* the GArray created above is only borrowed for the call */
%typemap(freearg) GArray *x, GArray *flags, GArray *xs {
    if ($1) g_array_free($1, TRUE);
}

/* GArray of int -> Octave row vector; the wrapper appends _outv on its own
   (out typemaps cannot be scoped, see xlist.i) */
%typemap(out) GArray * {
    int len = (int) $1->len;
    Matrix row(1, len);
    for (int i = 0; i < len; i++) {
        row(i) = (double) g_array_index($1, int, i);
    }
    if ($1) g_array_free($1, TRUE);
    _outv = row;
}
