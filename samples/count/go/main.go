// -!- go -!- 
// Copyright (C) 2026 Detlef Groth.
//
// All rights reserved.
//
package main

/*
#cgo pkg-config: glib-2.0
#include <stdlib.h>
#include "count.h"
*/
import "C"

func main() {
    count := C.Count_New()
    if count == nil {
	panic("Count_New failed")
    }
    defer C.Count_Delete(count)
    
    C.Count_PrintList(count)
}
