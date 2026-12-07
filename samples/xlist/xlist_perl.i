/* Typemaps: Perl array reference <-> GArray of int / bool / double
   (the conversion is chosen by parameter name, see the comment in xlist.i) */

/* Perl array reference -> GArray of int */
%typemap(in) GArray *x {
    if (!SvROK($input) || SvTYPE(SvRV($input)) != SVt_PVAV) {
        SWIG_exception_fail(SWIG_TypeError, "Expected an array reference of integers");
    }
    {
        AV *av = (AV *) SvRV($input);
        I32 last = av_len(av);
        $1 = g_array_new(FALSE, FALSE, sizeof(int));
        for (I32 i = 0; i <= last; i++) {
            SV **elem = av_fetch(av, i, 0);
            /* on error the freearg typemap below frees $1 */
            if (elem == NULL || !looks_like_number(*elem)) {
                SWIG_exception_fail(SWIG_TypeError, "List element is not a number");
            }
            int value = (int) SvIV(*elem);
            g_array_append_val($1, value);
        }
    }
}

/* Perl array reference -> GArray of bool (1 byte, not glib's gboolean).
   Perl has no strict boolean type, so its usual truthiness is used:
   0, empty string and undef are false, everything else is true. */
%typemap(in) GArray *flags {
    if (!SvROK($input) || SvTYPE(SvRV($input)) != SVt_PVAV) {
        SWIG_exception_fail(SWIG_TypeError, "Expected an array reference of booleans");
    }
    {
        AV *av = (AV *) SvRV($input);
        I32 last = av_len(av);
        $1 = g_array_new(FALSE, FALSE, sizeof(bool));
        for (I32 i = 0; i <= last; i++) {
            SV **elem = av_fetch(av, i, 0);
            /* on error the freearg typemap below frees $1 */
            if (elem == NULL) {
                SWIG_exception_fail(SWIG_TypeError, "Missing list element");
            }
            /* Perl truthiness decides: 0, "", undef are false - like a
               Perl "if" would, so [1,"x",1,1] means true,true-ish etc. */
            bool value = SvTRUE(*elem) ? true : false;
            g_array_append_val($1, value);
        }
    }
}

/* Perl array reference -> GArray of double */
%typemap(in) GArray *xs {
    if (!SvROK($input) || SvTYPE(SvRV($input)) != SVt_PVAV) {
        SWIG_exception_fail(SWIG_TypeError, "Expected an array reference of numbers");
    }
    {
        AV *av = (AV *) SvRV($input);
        I32 last = av_len(av);
        $1 = g_array_new(FALSE, FALSE, sizeof(double));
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
            g_array_append_val($1, value);
        }
    }
}

/* the GArray created above is only borrowed for the call */
%typemap(freearg) GArray *x, GArray *flags, GArray *xs {
    if ($1) g_array_free($1, TRUE);
}

/* GArray of int -> Perl array reference (out typemaps cannot be scoped) */
%typemap(out) GArray * {
    AV *av = newAV();
    for (unsigned int i = 0; i < $1->len; i++) {
        av_push(av, newSViv((IV) g_array_index($1, int, i)));
    }
    ST(argvi) = sv_2mortal(newRV_noinc((SV *) av));
    argvi++;
    if ($1) g_array_free($1, TRUE);
}
