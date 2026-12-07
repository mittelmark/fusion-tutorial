/* Typemaps: Python list <-> GArray of int */

/* Python list -> GArray of int */
%typemap(in) GArray * {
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

/* the GArray created above is only borrowed for the call */
%typemap(freearg) GArray * {
    if ($1) g_array_free($1, TRUE);
}

/* GArray of int -> Python list */
%typemap(out) GArray * {
    PyObject *py_list = PyList_New($1->len);
    for (unsigned int i = 0; i < $1->len; i++) {
        PyList_SetItem(py_list, i, PyLong_FromLong(g_array_index($1, int, i)));
    }
    $result = py_list;
    if ($1) g_array_free($1, TRUE);
}
