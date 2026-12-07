/* Typemaps: Python list <-> GQueue of char*
   (the queue is a Queue<string>; see the comment in gqueue.i) */

/* Python list -> GQueue of char* (elements are g_strdup'd, owned) */
%typemap(in) GQueue *q {
    if (!PyList_Check($input)) {
        PyErr_SetString(PyExc_TypeError, "Expected a list of strings");
        return NULL;
    }
    $1 = g_queue_new();
    Py_ssize_t size = PyList_Size($input);
    for (Py_ssize_t i = 0; i < size; i++) {
        PyObject *item = PyList_GetItem($input, i);
        $1 = g_queue_push_tail($1, g_strdup(PyUnicode_AsUTF8(item)));
    }
}

/* the GQueue created above owns its char* elements */
%typemap(freearg) GQueue *q {
    if ($1) g_queue_free_full($1, g_free);
}

/* const char * -> Python str. The returned pointer points *into* the input
   queue (Front borrows it), so we must copy it - do NOT free it here. */
%typemap(out) const char * {
    $result = PyUnicode_FromString($1);
}
