/* Typemaps: Perl array ref <-> GQueue of char*
   (the queue is a Queue<string>; see the comment in gqueue.i) */

/* Perl array ref -> GQueue of char* (elements are g_strdup'd, owned) */
%typemap(in) GQueue *q {
    if (!SvROK($input) || SvTYPE(SvRV($input)) != SVt_PVAV) {
        SWIG_exception_fail(SWIG_TypeError, "Expected an array reference of strings");
    }
    $1 = g_queue_new();
    {
        AV *av = (AV *) SvRV($input);
        I32 last = av_len(av);
        for (I32 i = 0; i <= last; i++) {
            SV **elem = av_fetch(av, i, 0);
            if (elem == NULL || !SvOK(*elem)) {
                SWIG_exception_fail(SWIG_TypeError, "Missing list element");
            }
            $1 = g_queue_push_tail($1, g_strdup(SvPV_nolen(*elem)));
        }
    }
}

/* the GQueue created above owns its char* elements */
%typemap(freearg) GQueue *q {
    if ($1) g_queue_free_full($1, g_free);
}

/* const char * -> Perl SV string. The pointer points into the input queue
   (Front borrows it), so copy it - do NOT free it. */
%typemap(out) const char * {
    ST(argvi) = newSVpvn($1, strlen($1));
    argvi++;
}
