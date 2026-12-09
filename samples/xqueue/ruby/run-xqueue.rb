require './xqueue'
xq = Xqueue.XQueue_New()
q = ["the", "quick", "brown", "fox"]
puts Xqueue.XQueue_CountWords(xq, q)
puts Xqueue.XQueue_Front(xq, q)
# the iq/bq/dq in-typemaps build the queues from these arrays
puts Xqueue.XQueue_SumInt(xq, [1,2,3,4])
puts Xqueue.XQueue_CountTrue(xq, [true, false, true, true])
# Float::NAN - mean skips it, like R's mean(xs, na.rm = TRUE)
puts Xqueue.XQueue_MeanDouble(xq, [1.0, Float::NAN, 4.0])
Xqueue.XQueue_Delete(xq)
