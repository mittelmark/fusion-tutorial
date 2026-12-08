/* Typemaps: Octave cell array <-> XQueue of char*
   (the queue is a Queue<string>; see the comment in xqueue.i) */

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

/* the GQueue created above owns its char* elements */
%typemap(freearg) GQueue *q {
    if ($1) g_queue_free_full($1, g_free);
}

/* const char * -> Octave string. The pointer points into the input queue
   (Front borrows it), so copy it into a std::string - do NOT free it. */
%typemap(out) const char * {
    _outv = std::string($1 ? $1 : "");
}
