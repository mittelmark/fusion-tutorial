#!/usr/bin/env lua
local xqueue = require("xqueue")
local q = {"the", "quick", "brown", "fox"}
local xq = xqueue.XQueue_New()
print(xqueue.XQueue_CountWords(xq, q))
print(xqueue.XQueue_Front(xq, q))
xqueue.XQueue_Delete(xq)
