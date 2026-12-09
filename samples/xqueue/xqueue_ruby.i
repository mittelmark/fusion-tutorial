/* Typemaps: Ruby array <-> XQueue of string / int / bool / double elements
   (the conversion is chosen by parameter name, see the comment in xqueue.i) */

/* Ruby array -> XQueue of char* (elements are g_strdup'd, owned) */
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
            g_queue_push_tail($1, g_strdup(RSTRING_PTR(elem)));
        }
    }
}

/* Ruby array -> XQueue of GINT_TO_POINTER-boxed ints */
%typemap(in) GQueue *iq {
    if (!RB_TYPE_P($input, T_ARRAY)) {
        SWIG_exception_fail(SWIG_TypeError, "Expected an array of integers");
    }
    $1 = g_queue_new();
    {
        long n = RARRAY_LEN($input);
        for (long i = 0; i < n; i++) {
            VALUE elem = RARRAY_AREF($input, i);
            /* on error the freearg typemap below frees $1 */
            if (!RB_INTEGER_TYPE_P(elem)) {
                SWIG_exception_fail(SWIG_TypeError, "List element is not an integer");
            }
            g_queue_push_tail($1, GINT_TO_POINTER(NUM2INT(elem)));
        }
    }
}

/* Ruby array -> XQueue of boxed booleans - false is a NULL pointer, because
   CountTrue casts the popped pointer straight to bool */
%typemap(in) GQueue *bq {
    if (!RB_TYPE_P($input, T_ARRAY)) {
        SWIG_exception_fail(SWIG_TypeError, "Expected an array of booleans");
    }
    $1 = g_queue_new();
    {
        long n = RARRAY_LEN($input);
        for (long i = 0; i < n; i++) {
            VALUE elem = RARRAY_AREF($input, i);
            /* on error the freearg typemap below frees $1 */
            if (!RB_TYPE_P(elem, T_TRUE) && !RB_TYPE_P(elem, T_FALSE)) {
                SWIG_exception_fail(SWIG_TypeError, "List element is not a boolean");
            }
            g_queue_push_tail($1, GINT_TO_POINTER(elem == Qtrue ? 1 : 0));
        }
    }
}

/* Ruby array -> XQueue of union-punned doubles (Float::NAN is a missing
   value - MeanDouble skips it) */
%typemap(in) GQueue *dq {
    if (!RB_TYPE_P($input, T_ARRAY)) {
        SWIG_exception_fail(SWIG_TypeError, "Expected an array of numbers");
    }
    $1 = g_queue_new();
    {
        long n = RARRAY_LEN($input);
        for (long i = 0; i < n; i++) {
            VALUE elem = RARRAY_AREF($input, i);
            /* the type check keeps NUM2DBL from raising, which would
               skip the freearg typemap below */
            if (!RB_INTEGER_TYPE_P(elem) && !RB_TYPE_P(elem, T_FLOAT)) {
                SWIG_exception_fail(SWIG_TypeError, "List element is not a number");
            }
            g_queue_push_tail($1, xqueue_box_double(NUM2DBL(elem)));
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

/* const char * -> Ruby string. The pointer points into the input queue
   (Front borrows it), so copy it with rb_str_new - do NOT free it. */
%typemap(out) const char * {
    vresult = rb_str_new_cstr($1);
}
