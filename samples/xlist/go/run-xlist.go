// Go example for XList.fu: the generated C code is called through cgo,
// no Swig wrapper is involved - the C API is used as is.

package main

/*
#cgo pkg-config: glib-2.0
#include <stdlib.h>
#include "xlist.h"
*/
import "C"
import (
	"fmt"
	"math"
	"unsafe"
)

// garrayInts exposes the contents of a Fusion List<int> (a GArray of int).
func garrayInts(a *C.GArray) []C.int {
	if a == nil || a.len == 0 {
		return nil
	}
	return unsafe.Slice((*C.int)(unsafe.Pointer(a.data)), int(a.len))
}

func main() {
	values := []C.int{1, 2, 3, 4}
	x := C.g_array_new(C.FALSE, C.FALSE, C.guint(unsafe.Sizeof(C.int(0))))
	for i := range values {
		C.g_array_append_vals(x, C.gconstpointer(unsafe.Pointer(&values[i])), 1)
	}
	xl := C.XList_New()
	y := C.XList_AddValue(xl, x, 2)
	for _, e := range garrayInts(y) {
		fmt.Println(e)
	}
	C.g_array_free(x, C.TRUE)
	C.g_array_free(y, C.TRUE)

	// List<bool> is a GArray of 1-byte booleans: 0 = false, 1 = true
	flags := []byte{1, 0, 1, 1}
	b := C.g_array_new(C.FALSE, C.FALSE, C.guint(1))
	for i := range flags {
		C.g_array_append_vals(b, C.gconstpointer(unsafe.Pointer(&flags[i])), 1)
	}
	idx := C.XList_Which(xl, b)
	for _, e := range garrayInts(idx) {
		fmt.Println(e)
	}
	C.g_array_free(b, C.TRUE)
	C.g_array_free(idx, C.TRUE)

	// math.NaN() (missing value) - mean skips it, countMissing counts it
	xs := []C.double{1.0, C.double(math.NaN()), 4.0}
	d := C.g_array_new(C.FALSE, C.FALSE, C.guint(unsafe.Sizeof(C.double(0))))
	for i := range xs {
		C.g_array_append_vals(d, C.gconstpointer(unsafe.Pointer(&xs[i])), 1)
	}
	fmt.Println(float64(C.XList_Mean(xl, d)))
	fmt.Println(int(C.XList_CountMissing(xl, d)))
	C.g_array_free(d, C.TRUE)

	C.XList_Delete(xl)
}
