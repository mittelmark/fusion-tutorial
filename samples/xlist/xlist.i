/* SWIG interface for XList.fu - the language specific typemaps live in the
   files below.

   Fusion's List<int>, List<bool> and List<double> all become a plain
   GArray * in C, so each list parameter is converted by a typemap scoped to
   its *parameter name* (SWIG matches a name before a plain type match):

       x     -> List<int>      (AddValue)
       flags -> List<bool>     (Which)  - a GArray of 1-byte bools, NOT glib's
       xs    -> List<double>   (Mean)   4-byte gboolean - see the note there

   Every new List parameter therefore needs its own (in)+(freearg) pair in the
   language file. The (out) typemap cannot be scoped - SWIG always names the
   result variable "result" - so only List<int> results are converted back to
   a native list for now (a scalar double return like Mean's is native anyway). */

%module xlist

%{
#include <stdbool.h>
#include <math.h>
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
#elif defined(SWIGOCTAVE)
%include "xlist_octave.i"
#endif

%include "xlist.h"
