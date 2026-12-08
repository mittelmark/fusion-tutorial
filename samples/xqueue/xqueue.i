/* SWIG interface for XQueue.fu - the language specific typemaps live in the
   files below.

   Fusion's Queue<string> becomes a GLib GQueue of char* in C. Each queue
   parameter is converted by a typemap scoped to its *parameter name* (SWIG
   matches a name before a plain type match):

        q -> Queue<string>  (CountWords, Front)

   A GQueue of char* differs from xlist's GArrays in two ways that matter for
   the typemaps:
     - the elements are *owned* C strings (g_strdup'd in the in typemap), so
       the freearg/out typemaps free them with g_queue_free_full(q, g_free);
     - Front returns a const char* that points *into* the input queue, so the
       out typemap must NOT free it (it is borrowed, not owned) - it copies
       the string into the language side instead. */

%module xqueue

%{
#include <glib.h>
#include "xqueue.h"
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
