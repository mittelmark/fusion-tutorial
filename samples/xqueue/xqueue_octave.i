/* Typemaps: Octave vector <-> XQueue of string / int / bool / double
   elements (the conversion is chosen by parameter name, see the comment in
   xqueue.i) */

%{
#include <cmath>
%}

/* Octave cell array of strings -> XQueue of char* (elements owned) */
%typemap(in) GQueue *q {
    octave_value ov = $input;
    if (!ov.iscell()) {
        SWIG_exception_fail(SWIG_TypeError, "Expected a cell array of strings");
    }
    $1 = g_queue_new();
    {
        Cell m = ov.cell_value();
        octave_idx_type n = m.numel();
        for (octave_idx_type i = 0; i < n; i++) {
            /* on error the freearg typemap below frees $1 */
            if (!m(i).is_string()) {
                SWIG_exception_fail(SWIG_TypeError, "List element is not a string");
            }
            /* String was removed from Octave, string_value() returns
               std::string since Octave 4 */
            std::string s = m(i).string_value();
            g_queue_push_tail($1, g_strdup(s.c_str()));
        }
    }
}

/* Octave numeric vector -> XQueue of GINT_TO_POINTER-boxed ints */
%typemap(in) GQueue *iq {
    octave_value ov = $input;
    if (!ov.isreal() || !ov.isnumeric()) {
        SWIG_exception_fail(SWIG_TypeError, "Expected a numeric vector of integers");
    }
    Matrix m = ov.matrix_value();
    octave_idx_type n = m.numel();
    $1 = g_queue_new();
    for (octave_idx_type i = 0; i < n; i++) {
        /* on error the freearg typemap below frees $1 */
        if (std::isnan(m(i))) {
            SWIG_exception_fail(SWIG_TypeError, "List element is not a number");
        }
        g_queue_push_tail($1, GINT_TO_POINTER((int) m(i)));
    }
}

/* Octave logical or numeric vector -> XQueue of boxed booleans - false is
   a NULL pointer, because CountTrue casts the popped pointer straight to
   bool. logical([1 0 1 1]) as well as plain [1 0 1 1] is accepted,
   non-zero means true like in Octave's find() */
%typemap(in) GQueue *bq {
    octave_value ov = $input;
    if (!ov.isreal() || !(ov.isnumeric() || ov.islogical())) {
        SWIG_exception_fail(SWIG_TypeError, "Expected a logical vector of booleans");
    }
    Matrix m = ov.matrix_value();
    octave_idx_type n = m.numel();
    $1 = g_queue_new();
    for (octave_idx_type i = 0; i < n; i++) {
        /* on error the freearg typemap below frees $1 */
        if (std::isnan(m(i))) {
            SWIG_exception_fail(SWIG_TypeError, "List element is not a boolean");
        }
        g_queue_push_tail($1, GINT_TO_POINTER(m(i) != 0.0 ? 1 : 0));
    }
}

/* Octave numeric vector -> XQueue of union-punned doubles - NaN is a
   valid missing value here, it passes through and MeanDouble skips it */
%typemap(in) GQueue *dq {
    octave_value ov = $input;
    if (!ov.isreal() || !ov.isnumeric()) {
        SWIG_exception_fail(SWIG_TypeError, "Expected a numeric vector");
    }
    Matrix m = ov.matrix_value();
    octave_idx_type n = m.numel();
    $1 = g_queue_new();
    for (octave_idx_type i = 0; i < n; i++) {
        g_queue_push_tail($1, xqueue_box_double(m(i)));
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

/* const char * -> Octave string. The pointer points into the input queue
   (Front borrows it), so copy it into a std::string - do NOT free it. */
%typemap(out) const char * {
    _outv = std::string($1 ? $1 : "");
}
