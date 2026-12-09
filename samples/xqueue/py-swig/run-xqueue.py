#!/usr/bin/env python3
import xqueue

# a GLib GQueue of strings - the SWIG in-typemap builds it from a list
q = ["the", "quick", "brown", "fox"]
xq = xqueue.XQueue_New()
print(xqueue.XQueue_CountWords(xq, q))
print(xqueue.XQueue_Front(xq, q))

# the iq/bq/dq in-typemaps build the queues too: ints and bools are boxed
# with GINT_TO_POINTER, doubles are union-punned (see BUG.md)
print(xqueue.XQueue_SumInt(xq, [1, 2, 3, 4]))
print(xqueue.XQueue_CountTrue(xq, [True, False, True, True]))
# float("nan") (missing value) - mean skips it, like R's mean(xs, na.rm = TRUE)
print(xqueue.XQueue_MeanDouble(xq, [1.0, float("nan"), 4.0]))
xqueue.XQueue_Delete(xq)
