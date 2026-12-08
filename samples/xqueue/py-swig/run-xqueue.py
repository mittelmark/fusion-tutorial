#!/usr/bin/env python3
import xqueue

# a GLib GQueue of strings - the SWIG in-typemap builds it from a list
q = ["the", "quick", "brown", "fox"]
xq = xqueue.XQueue_New()
print(xqueue.XQueue_CountWords(xq, q))
print(xqueue.XQueue_Front(xq, q))
xqueue.XQueue_Delete(xq)
