/* SWIG interface for XQueue.fu - the language specific typemaps live in the
   files below.

   Fusion's Queue<T> becomes a GLib GQueue in C. Each queue parameter is
   converted by a typemap scoped to its *parameter name* (SWIG matches a
   name before a plain type match), so the names in the .fu source are part
   of this interface:

        q  -> Queue<string>  (CountWords, Front)
        iq -> Queue<int>     (SumInt)
        bq -> Queue<bool>    (CountTrue)
        dq -> Queue<double>  (MeanDouble)

   The queues differ in how their elements are boxed:

     - Queue<string> holds *owned* C strings (g_strdup'd in the in
       typemap), so the freearg/out typemaps free them with
       g_queue_free_full(q, g_free);
     - Queue<int> and Queue<bool> hold GINT_TO_POINTER-boxed values - a
       false boolean is a NULL pointer, because CountTrue casts the popped
       pointer straight to bool. Nothing is heap-allocated there, so the
       freearg typemaps for iq/bq only free the queue structure;
     - Queue<double> holds union-punned doubles (xqueue_box_double below),
       the bit pattern fut's C backend reads back - see BUG.md;
     - Front returns a const char* that points *into* the input queue, so
       the out typemap must NOT free it (it is borrowed, not owned) - it copies
       the string into the language side instead. */

%module xqueue

%{
#include <glib.h>
#include "xqueue.h"

/* Box a double into the gpointer a Queue<double> element is stored as.
   fut's C backend unboxes it with the same union punning (see BUG.md), so
   the in typemaps for dq must push the identical bit pattern. */
static gpointer xqueue_box_double(double value)
{
    union { double f; gpointer p; } u;
    u.p = NULL;
    u.f = value;
    return u.p;
}
%}

/* SWIG only needs the name of the type to match the typemaps below,
   the real definition is taken from <glib.h> in the compiled wrapper. */
typedef struct _GQueue GQueue;

#ifdef SWIGPYTHON
%include "xqueue_py.i"
#elif defined(SWIGLUA)
%include "xqueue_lua.i"
#elif defined(SWIGTCL)
%include "xqueue_tcl.i"
#elif defined(SWIGPERL)
%include "xqueue_perl.i"
#elif defined(SWIGR)
%include "xqueue_r.i"
#elif defined(SWIGRUBY)
%include "xqueue_ruby.i"
#elif defined(SWIGOCTAVE)
%include "xqueue_octave.i"
#endif

%include "xqueue.h"
