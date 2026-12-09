/* Typemaps: Python list <-> XQueue of string / int / bool / double elements
   (the conversion is chosen by parameter name, see the comment in xqueue.i) */

/* Python list -> XQueue of char* (elements are g_strdup'd, owned) */
%typemap(in) GQueue *q {
    if (!PyList_Check($input)) {
        PyErr_SetString(PyExc_TypeError, "Expected a list of strings");
        return NULL;
    }
    $1 = g_queue_new();
    Py_ssize_t size = PyList_Size($input);
    for (Py_ssize_t i = 0; i < size; i++) {
        PyObject *item = PyList_GetItem($input, i);
        /* on error the freearg typemap below frees $1 */
        if (!PyUnicode_Check(item)) {
            PyErr_SetString(PyExc_TypeError, "List element is not a string");
            SWIG_fail;
        }
        g_queue_push_tail($1, g_strdup(PyUnicode_AsUTF8(item)));
    }
}

/* Python list of ints -> XQueue of GINT_TO_POINTER-boxed ints */
%typemap(in) GQueue *iq {
    if (!PyList_Check($input)) {
        PyErr_SetString(PyExc_TypeError, "Expected a list of integers");
        return NULL;
    }
    $1 = g_queue_new();
    Py_ssize_t size = PyList_Size($input);
    for (Py_ssize_t i = 0; i < size; i++) {
        PyObject *item = PyList_GetItem($input, i);
        long value = PyLong_AsLong(item);
        /* on error the freearg typemap below frees $1 */
        if (value == -1 && PyErr_Occurred()) {
            SWIG_fail;
        }
        g_queue_push_tail($1, GINT_TO_POINTER((int) value));
    }
}

/* Python list of booleans -> XQueue of boxed booleans - false is a NULL
   pointer, CountTrue casts the popped pointer straight to bool */
%typemap(in) GQueue *bq {
    if (!PyList_Check($input)) {
        PyErr_SetString(PyExc_TypeError, "Expected a list of booleans");
        return NULL;
    }
    $1 = g_queue_new();
    Py_ssize_t size = PyList_Size($input);
    for (Py_ssize_t i = 0; i < size; i++) {
        PyObject *item = PyList_GetItem($input, i);
        /* on error the freearg typemap below frees $1 */
        if (!PyBool_Check(item)) {
            PyErr_SetString(PyExc_TypeError, "List element is not a boolean");
            SWIG_fail;
        }
        g_queue_push_tail($1, GINT_TO_POINTER(item == Py_True ? 1 : 0));
    }
}

/* Python list of numbers -> XQueue of union-punned doubles
   (float("nan") passes through - MeanDouble skips it) */
%typemap(in) GQueue *dq {
    if (!PyList_Check($input)) {
        PyErr_SetString(PyExc_TypeError, "Expected a list of numbers");
        return NULL;
    }
    $1 = g_queue_new();
    Py_ssize_t size = PyList_Size($input);
    for (Py_ssize_t i = 0; i < size; i++) {
        PyObject *item = PyList_GetItem($input, i);
        double value = PyFloat_AsDouble(item);
        /* on error the freearg typemap below frees $1 */
        if (value == -1.0 && PyErr_Occurred()) {
            SWIG_fail;
        }
        g_queue_push_tail($1, xqueue_box_double(value));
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

/* const char * -> Python str. The returned pointer points *into* the input
   queue (Front borrows it), so we must copy it - do NOT free it here. */
%typemap(out) const char * {
    $result = PyUnicode_FromString($1);
}
