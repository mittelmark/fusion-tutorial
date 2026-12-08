# Why the class is named `XQueue` and not `GQueue`

This sample's Fusion class is deliberately named **`XQueue`**, not `GQueue`,
to avoid a name collision with the **GLib type** the C target maps to.

## The collision (what happens if you name the class `GQueue`)

If the class were `GQueue`, `fut`'s C backend would emit, into the generated
header, *both*:

```c
#include <glib.h>
typedef struct GQueue GQueue;      /* opaque redeclaration for the class */
```

but `glib.h` already defines `GQueue` as `struct _GQueue`. Two different
typedefs for the same name -> **conflicting typedef, does not compile**. The
generated body additionally reads `q->length` / `g_queue_peek_head(q)` (the
real GLib layout), which the opaque re-declaration does not provide, so the
C fails in two places.

## Why the neutral name fixes it

Naming the class `XQueue` means the header emits
`typedef struct XQueue XQueue;` (no clash with glib) and the `Queue<string>`
parameter transpiles to the **real GLib `GQueue *`**. The C then compiles,
links and runs (`4 the`), which is exactly what unblocked `c-run` and every
target that builds that C (SWIG, Go cgo, Rust FFI).

## Status

- Class name: **`XQueue`** (a neutral name, matching the repo's `XList`
  convention, and it sidesteps the GLib `GQueue` type).
- The C target is **not** blocked; `c-run` and the SWIG/Go/Rust targets build
  and run with it.
- Naming any Fusion class `GQueue` (or any other name that collides with a
  GLib type) would re-introduce the conflict above. Keep the sample's class
  name neutral.
