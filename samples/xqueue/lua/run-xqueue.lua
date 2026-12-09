#!/usr/bin/env lua
local xqueue = require("xqueue")
local q = {"the", "quick", "brown", "fox"}
local xq = xqueue.XQueue_New()
print(xqueue.XQueue_CountWords(xq, q))
print(xqueue.XQueue_Front(xq, q))
-- the iq/bq/dq in-typemaps build the queues from these tables
print(xqueue.XQueue_SumInt(xq, {1, 2, 3, 4}))
print(xqueue.XQueue_CountTrue(xq, {true, false, true, true}))
-- 0/0 is Lua's NaN - mean skips it, like R's mean(xs, na.rm = TRUE)
print(xqueue.XQueue_MeanDouble(xq, {1.0, 0/0, 4.0}))
xqueue.XQueue_Delete(xq)
