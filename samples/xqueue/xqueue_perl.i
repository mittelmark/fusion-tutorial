/* Typemaps: Perl array ref <-> XQueue of string / int / bool / double
   elements (the conversion is chosen by parameter name, see the comment in
   xqueue.i) */

/* Perl array ref -> XQueue of char* (elements are g_strdup'd, owned) */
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
            g_queue_push_tail($1, g_strdup(SvPV_nolen(*elem)));
        }
    }
}

/* Perl array ref -> XQueue of GINT_TO_POINTER-boxed ints */
%typemap(in) GQueue *iq {
    if (!SvROK($input) || SvTYPE(SvRV($input)) != SVt_PVAV) {
        SWIG_exception_fail(SWIG_TypeError, "Expected an array reference of integers");
    }
    $1 = g_queue_new();
    {
        AV *av = (AV *) SvRV($input);
        I32 last = av_len(av);
        for (I32 i = 0; i <= last; i++) {
            SV **elem = av_fetch(av, i, 0);
            /* on error the freearg typemap below frees $1 */
            if (elem == NULL || !looks_like_number(*elem)) {
                SWIG_exception_fail(SWIG_TypeError, "List element is not a number");
            }
            int value = (int) SvIV(*elem);
            g_queue_push_tail($1, GINT_TO_POINTER(value));
        }
    }
}

/* Perl array ref -> XQueue of boxed booleans - false is a NULL pointer,
   because CountTrue casts the popped pointer straight to bool.
   Perl has no strict boolean type, so its usual truthiness is used:
   0, empty string and undef are false, everything else is true. */
%typemap(in) GQueue *bq {
    if (!SvROK($input) || SvTYPE(SvRV($input)) != SVt_PVAV) {
        SWIG_exception_fail(SWIG_TypeError, "Expected an array reference of booleans");
    }
    $1 = g_queue_new();
    {
        AV *av = (AV *) SvRV($input);
        I32 last = av_len(av);
        for (I32 i = 0; i <= last; i++) {
            SV **elem = av_fetch(av, i, 0);
            /* on error the freearg typemap below frees $1 */
            if (elem == NULL) {
                SWIG_exception_fail(SWIG_TypeError, "Missing list element");
            }
            int value = SvTRUE(*elem) ? 1 : 0;
            g_queue_push_tail($1, GINT_TO_POINTER(value));
        }
    }
}

/* Perl array ref -> XQueue of union-punned doubles (undef is Perl's
   missing value marker: it becomes NaN, which MeanDouble skips) */
%typemap(in) GQueue *dq {
    if (!SvROK($input) || SvTYPE(SvRV($input)) != SVt_PVAV) {
        SWIG_exception_fail(SWIG_TypeError, "Expected an array reference of numbers");
    }
    $1 = g_queue_new();
    {
        AV *av = (AV *) SvRV($input);
        I32 last = av_len(av);
        for (I32 i = 0; i <= last; i++) {
            SV **elem = av_fetch(av, i, 0);
            double value;
            /* on error the freearg typemap below frees $1 */
            if (elem == NULL) {
                SWIG_exception_fail(SWIG_TypeError, "List element is not a number");
            }
            if (!looks_like_number(*elem)) {
                if (SvOK(*elem)) {
                    SWIG_exception_fail(SWIG_TypeError, "List element is not a number");
                }
                value = NAN; /* undef is Perl's missing value marker */
            } else {
                value = SvNV(*elem);
            }
            g_queue_push_tail($1, xqueue_box_double(value));
        }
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

/* const char * -> Perl SV string. The pointer points into the input queue
   (Front borrows it), so copy it - do NOT free it. */
%typemap(out) const char * {
    ST(argvi) = newSVpvn($1, strlen($1));
    argvi++;
}
