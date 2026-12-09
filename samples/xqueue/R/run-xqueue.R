dyn.load(paste("xqueue", .Platform$dynlib.ext, sep=""))
source("xqueue.R")
xq = XQueue_New()
q = c("the", "quick", "brown", "fox")
cat(XQueue_CountWords(xq, q), "\n", sep = "")
cat(XQueue_Front(xq, q), "\n", sep = "")
# the iq/bq/dq in-typemaps build the queues from these vectors
cat(XQueue_SumInt(xq, c(1,2,3,4)), "\n", sep = "")
cat(XQueue_CountTrue(xq, c(TRUE, FALSE, TRUE, TRUE)), "\n", sep = "")
# NA is R's missing value - mean skips it na.rm-style
cat(XQueue_MeanDouble(xq, c(1.0, NA, 4.0)), "\n", sep = "")
# invisible() keeps Rscript from printing Delete's return value - the
# output must be identical across all targets
invisible(XQueue_Delete(xq))
