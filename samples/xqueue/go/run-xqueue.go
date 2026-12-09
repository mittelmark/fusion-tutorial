// Go example for XQueue.fu: the generated C code is called through cgo,
// no Swig wrapper is involved - the C API is used as is.

package main

/*
#cgo pkg-config: glib-2.0
#include <stdlib.h>
#include "xqueue.h"

// Box the elements of the numeric queues exactly the way fut's C backend
// stores them: int and bool values with GINT_TO_POINTER - the C backend
// reads ints back with GPOINTER_TO_INT and casts a popped bool pointer
// straight to bool, so false must be the NULL pointer GINT_TO_POINTER(0)
// yields. Doubles are union-punned, the bit pattern MeanDouble reads back
// (see BUG.md). The helpers are static because cgo compiles the preamble
// into more than one translation unit.
static gpointer box_int(int value)
{
	return GINT_TO_POINTER(value);
}

static gpointer box_double(double value)
{
	union { double f; gpointer p; } u;
	u.p = NULL;
	u.f = value;
	return u.p;
}
*/
import "C"
import (
	"fmt"
	"math"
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

	// Queue<int> - box_int does GINT_TO_POINTER, a macro cgo cannot call
	// itself; nothing is allocated, the ints live in the pointer slot
	iq := C.g_queue_new()
	for _, v := range []int{1, 2, 3, 4} {
		C.g_queue_push_tail(iq, C.box_int(C.int(v)))
	}
	fmt.Println(int(C.XQueue_SumInt(xq, iq)))
	C.g_queue_free(iq)

	// Queue<bool> - box_int(0) is the NULL pointer that CountTrue casts
	// to false, box_int(1) the non-NULL one it casts to true
	bq := C.g_queue_new()
	for _, v := range []bool{true, false, true, true} {
		var value C.int
		if v {
			value = 1
		}
		C.g_queue_push_tail(bq, C.box_int(value))
	}
	fmt.Println(int(C.XQueue_CountTrue(xq, bq)))
	C.g_queue_free(bq)

	// Queue<double> - box_double pushes the raw bits, the union pun of the
	// generated C reads them back; math.NaN() is the missing value the
	// mean skips
	dq := C.g_queue_new()
	for _, v := range []float64{1.0, math.NaN(), 4.0} {
		C.g_queue_push_tail(dq, C.box_double(C.double(v)))
	}
	fmt.Println(float64(C.XQueue_MeanDouble(xq, dq)))
	C.g_queue_free(dq)

	C.XQueue_Delete(xq)
}
