/* SWIG interface for XList.fu - the language specific typemaps for
   the GArray* values (Fusion List<int>) live in the files below. */

%module xlist

%{
#include <glib.h>
#include "xlist.h"
%}

/* SWIG only needs the name of the type to match the typemaps below,
   the real definition is taken from <glib.h> in the compiled wrapper. */
typedef struct _GArray GArray;

#ifdef SWIGPYTHON
%include "xlist_py.i"
#elif defined(SWIGLUA)
%include "xlist_lua.i"
#elif defined(SWIGTCL)
%include "xlist_tcl.i"
#elif defined(SWIGPERL)
%include "xlist_perl.i"
#elif defined(SWIGR)
%include "xlist_r.i"
#elif defined(SWIGRUBY)
%include "xlist_ruby.i"
#endif

%include "xlist.h"
