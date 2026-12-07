/* Typemaps: Perl array reference <-> GArray of int */

/* Perl array reference -> GArray of int */
%typemap(in) GArray * {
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

/* the GArray created above is only borrowed for the call */
%typemap(freearg) GArray * {
    if ($1) g_array_free($1, TRUE);
}

/* GArray of int -> Perl array reference */
%typemap(out) GArray * {
    AV *av = newAV();
    for (unsigned int i = 0; i < $1->len; i++) {
        av_push(av, newSViv((IV) g_array_index($1, int, i)));
    }
    ST(argvi) = sv_2mortal(newRV_noinc((SV *) av));
    argvi++;
    if ($1) g_array_free($1, TRUE);
}
