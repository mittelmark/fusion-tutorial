# C-backend bug: `Queue<T>` -> GLib `GQueue` does not compile

Status: **blocked, filed against upstream `fusionlanguage/fut`**
Affects: every `fut` target that transpiles to C, i.e. the `c-run` target here
and (because it compiles that same C) the SWIG, Go (cgo) and Rust (FFI)
wrappers. The 9 high-level targets (C++/C#/Java/D/JS/TS/Swift/Python) map
`Queue<T>` to native containers and are **unaffected**.

## Minimal reproduction

```f
public class GQueue {
	public GQueue() {
	}
	public int CountWords (Queue<string> q) {
		return(q.Count);
	}
	public string Front (Queue<string> q) {
		return(q.Count == 0) ? "" : q.Peek();
	}
}
```

`fut GQueue.fu -o gqueue.c`

## The two defects

**1. Conflicting typedef in the generated header.** `gqueue.h` emits:

```c
#include <glib.h>
typedef struct GQueue GQueue;      /* opaque, empty */
```

but `glib.h` already defines `GQueue` as `struct _GQueue`. Two different
typedefs for the same name -> does not compile:

```
gqueue.h:7: error: conflicting types for 'GQueue'; the existing type
   is 'struct GQueue'
        7 | typedef struct GQueue GQueue;
glib.h:38: note: previous declaration of 'GQueue' as 'struct _GQueue'
```

**2. The body assumes the real glib layout the header denies.** `gqueue.c`
does:

```c
int GQueue_CountWords(const GQueue *self, GQueue *q) {
	return (int) q->length;                 /* _GQueue.length */
}
const char *GQueue_Front(const GQueue *self, GQueue *q) {
	if (q->length == 0) return "";
	return (const char *) g_queue_peek_head(q);
}
```

i.e. it treats `q` as glib's `_GQueue` (a `length` field + `g_queue_*`
functions), which contradicts the opaque `typedef struct GQueue` the header
promised. With the correct glib type the body would compile; with the
emitted opaque type it does not (`'GQueue' has no member 'length'`).

## Expected

`Queue<T>` should map to the **real** `GQueue` type, so the generated C both
compiles and can call the `g_queue_*` functions. The header should not
re-`typedef` an opaque `GQueue` on top of glib's definition.

## Workarounds tried / notes

- The 7 `gqueue_*.i` SWIG typemap files in this folder are written but
  **cannot be built or verified** until the C bug is fixed (they compile the
  same broken C). They are committed so the design is captured; treat them as
  untested. The `gqueue.i` dispatcher and the high-level runners are the
  verified part.
- Hand-writing the C `GQueue` API (as `samples/swig/glist` does with plain
  GLib) would work, but drops the "driven by a `.fu`" property of this sample.
- The high-level targets need no workaround (native containers).
- Until the fix lands, `make c-run` in this folder refuses with the
  explanation above; the 9 high-level targets build and run.
