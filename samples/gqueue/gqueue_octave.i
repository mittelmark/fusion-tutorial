/* Typemaps: Octave cell array <-> GQueue of char*
   (the queue is a Queue<string>; see the comment in gqueue.i) */

/* Octave cell array of strings -> GQueue of char* (elements owned) */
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
            String s = String(m(i));
            const char *c = s.c_str();
            $1 = g_queue_push_tail($1, g_strdup(c ? c : ""));
        }
    }
}

/* the GQueue created above owns its char* elements */
%typemap(freearg) GQueue *q {
    if ($1) g_queue_free_full($1, g_free);
}

/* const char * -> Octave string. The pointer points into the input queue
   (Front borrows it), so copy it - do NOT free it. */
%typemap(out) const char * {
    _outv = String($1);
}
