// Go example for XQueue.fu: the generated C code is called through cgo,
// no Swig wrapper is involved - the C API is used as is.

package main

/*
#cgo pkg-config: glib-2.0
#include <stdlib.h>
#include "xqueue.h"
*/
import "C"
import (
	"fmt"
	"unsafe"
)

func main() {
	// a GLib GQueue of owned char* elements
	q := C.g_queue_new()
	// g_queue_push_tail wants a gpointer; the elements are g_malloc'd strings
	// that we own and must free with g_free below
	var elems []*C.char
	for _, w := range []string{"the", "quick", "brown", "fox"} {
		cw := C.CString(w)
		elems = append(elems, cw)
		C.g_queue_push_tail(q, C.gpointer(unsafe.Pointer(cw)))
	}

	xq := C.XQueue_New()
	fmt.Println(int(C.XQueue_CountWords(xq, q)))
	// Front returns a pointer into the queue - read it as a C string
	fmt.Println(C.GoString(C.XQueue_Front(xq, q)))

	// free each owned element, then the (now empty) queue structure
	for _, e := range elems {
		C.g_free(C.gpointer(unsafe.Pointer(e)))
	}
	C.g_queue_clear(q) // removes any remaining (freed) slots
	C.g_queue_free(q)  // free the queue structure itself (no per-element func)
	C.XQueue_Delete(xq)
}
