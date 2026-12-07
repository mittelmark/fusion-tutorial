/* Typemaps: Octave numeric vector <-> GArray of int */

/* Octave numeric vector -> GArray of int */
%typemap(in) GArray * {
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

/* the GArray created above is only borrowed for the call */
%typemap(freearg) GArray * {
    if ($1) g_array_free($1, TRUE);
}

/* GArray of int -> Octave row vector; the wrapper appends _outv on its own */
%typemap(out) GArray * {
    int len = (int) $1->len;
    Matrix row(1, len);
    for (int i = 0; i < len; i++) {
        row(i) = (double) g_array_index($1, int, i);
    }
    if ($1) g_array_free($1, TRUE);
    _outv = row;
}
