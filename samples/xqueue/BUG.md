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

## `Queue<double>` in the C backend (fut 3.3.10)

The C backend boxes queue elements as `gpointer`s. `Enqueue` wraps a double
correctly with a union:

```c
g_queue_push_tail(q, (union { double f; gpointer p; }) { value }.p);
```

but `Dequeue`/`Peek` unbox floats with a plain static cast:

```c
double value = (double) g_queue_pop_head(q);   /* invalid C */
```

A pointer-to-floating-point cast is not allowed in C, so the generated file
fails to compile. Integers (`GPOINTER_TO_INT`) and booleans are fine - only
`float`/`double` element queues are affected. Upstream `test/Queue.fu`
covers `int`, `byte` and `string` only, so `Queue<double>` was never tested
(`WriteQueueGet` in `GenC.fu` is the missing union branch; dictionary
lookups already do it right).

### Workaround in this sample

`MeanDouble` pops the element through a `#if C`-guarded `native` block that
performs the reverse union punning:

```csharp
#if C
native {
union { gpointer p; double f; } u;
u.p = g_queue_pop_head(q);
value = u.f;
}
#else
value = q.Dequeue();
#endif
```

Conditional compilation symbols come only from the `fut` command line, so
every recipe in this Makefile that builds the C backend passes `-D C`:
`c-run`, `go-run`, `rust-run` and the seven SWIG targets. The nine direct
high-level targets (`py c cpp cs d java js ts swift` - of which all but
`c-run` build other backends) are unaffected.

Delete the `#if C` block and the `-D C` flags once a fut release fixes
`WriteQueueGet`.

## `Queue<T>!` in the Swift backend (fut 3.3.10)

`make swift-run` does not build, and nothing the runner can do changes
that - the errors are in the **generated** `swift/Sources/xqueue/xqueue.swift`:

```
xqueue.swift:37:24: error: cannot convert value of type 'Int32' to specified type 'Int'
xqueue.swift:37:24: error: cannot use mutating member on immutable value: 'iq' is a 'let' constant
xqueue.swift:39:7:  error: cannot use mutating member on immutable value: 'iq' is a 'let' constant
xqueue.swift:52:27: error: cannot use mutating member on immutable value: 'dq' is a 'let' constant
xqueue.swift:57:7:  error: cannot use mutating member on immutable value: 'dq' is a 'let' constant
xqueue.swift:72:25: error: cannot use mutating member on immutable value: 'bq' is a 'let' constant
xqueue.swift:76:7:  error: cannot use mutating member on immutable value: 'bq' is a 'let' constant
```

Two backend problems, one per method family:

- the mutating methods (`SumInt`, `MeanDouble`, `CountTrue` - all marked
  `Queue<T>!` in `XQueue.fu`) are emitted with the Swift default
  `let` parameter, then `removeFirst()`/`append()` are called on it.
  Swift parameters are immutable unless declared `var` or `inout`, so the
  queue rotation needs a `var`/`inout` parameter (or a local copy);
- `sumInt` is declared `(_ q: [Int32])` but does
  `let value: Int = q.removeFirst()` - `Int32` is not `Int`.

`swift/run-xqueue.swift` is already written against the intended API
(`sumInt([Int32])`, `meanDouble([Double])`, `countTrue([Bool])`) and
produces no errors of its own, so the target should start working as soon
as the Swift backend emits the right parameter modifiers and converts the
popped element. Every other target of this sample runs (verified: `py c
cpp cs d java js ts go rust` plus the seven SWIG targets).
