/* Typemaps: Ruby array <-> GQueue of char*
   (the queue is a Queue<string>; see the comment in gqueue.i) */

/* Ruby array -> GQueue of char* (elements are g_strdup'd, owned) */
%typemap(in) GQueue *q {
    if (!RB_TYPE_P($input, T_ARRAY)) {
        SWIG_exception_fail(SWIG_TypeError, "Expected an array of strings");
    }
    $1 = g_queue_new();
    {
        long n = RARRAY_LEN($input);
        for (long i = 0; i < n; i++) {
            VALUE elem = RARRAY_AREF($input, i);
            if (!RB_TYPE_P(elem, T_STRING)) {
                SWIG_exception_fail(SWIG_TypeError, "List element is not a string");
            }
            $1 = g_queue_push_tail($1, g_strdup(RSTRING_PTR(elem)));
        }
    }
}

/* the GQueue created above owns its char* elements */
%typemap(freearg) GQueue *q {
    if ($1) g_queue_free_full($1, g_free);
}

/* const char * -> Ruby string. The pointer points into the input queue
   (Front borrows it), so copy it with rb_str_new - do NOT free it. */
%typemap(out) const char * {
    vresult = rb_str_new_cstr($1);
}
