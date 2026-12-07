/* Typemaps: Python list <-> GArray of int / bool / double
   (the conversion is chosen by parameter name, see the comment in xlist.i) */

/* Python list -> GArray of int */
%typemap(in) GArray *x {
    if (!PyList_Check($input)) {
        PyErr_SetString(PyExc_TypeError, "Expected a list of integers");
        return NULL;
    }
    $1 = g_array_new(FALSE, FALSE, sizeof(int));
    Py_ssize_t size = PyList_Size($input);
    for (Py_ssize_t i = 0; i < size; i++) {
        PyObject *item = PyList_GetItem($input, i);
        int value = (int) PyLong_AsLong(item);
        if (value == -1 && PyErr_Occurred()) {
            SWIG_fail; /* the freearg typemap below frees $1 */
        }
        g_array_append_val($1, value);
    }
}

/* Python list of booleans -> GArray of bool (1 byte, not glib's gboolean) */
%typemap(in) GArray *flags {
    if (!PyList_Check($input)) {
        PyErr_SetString(PyExc_TypeError, "Expected a list of booleans");
        return NULL;
    }
    $1 = g_array_new(FALSE, FALSE, sizeof(bool));
    Py_ssize_t size = PyList_Size($input);
    for (Py_ssize_t i = 0; i < size; i++) {
        PyObject *item = PyList_GetItem($input, i);
        if (!PyBool_Check(item)) {
            PyErr_SetString(PyExc_TypeError, "List element is not a boolean");
            SWIG_fail; /* the freearg typemap below frees $1 */
        }
        bool value = (item == Py_True);
        g_array_append_val($1, value);
    }
}

/* Python list of numbers -> GArray of double */
%typemap(in) GArray *xs {
    if (!PyList_Check($input)) {
        PyErr_SetString(PyExc_TypeError, "Expected a list of numbers");
        return NULL;
    }
    $1 = g_array_new(FALSE, FALSE, sizeof(double));
    Py_ssize_t size = PyList_Size($input);
    for (Py_ssize_t i = 0; i < size; i++) {
        PyObject *item = PyList_GetItem($input, i);
        double value = PyFloat_AsDouble(item);
        if (value == -1.0 && PyErr_Occurred()) {
            SWIG_fail; /* the freearg typemap below frees $1 */
        }
        g_array_append_val($1, value);
    }
}

/* the GArray created above is only borrowed for the call */
%typemap(freearg) GArray *x, GArray *flags, GArray *xs {
    if ($1) g_array_free($1, TRUE);
}

/* GArray of int -> Python list (out typemaps cannot be scoped, see xlist.i) */
%typemap(out) GArray * {
    PyObject *py_list = PyList_New($1->len);
    for (unsigned int i = 0; i < $1->len; i++) {
        PyList_SetItem(py_list, i, PyLong_FromLong(g_array_index($1, int, i)));
    }
    $result = py_list;
    if ($1) g_array_free($1, TRUE);
}
