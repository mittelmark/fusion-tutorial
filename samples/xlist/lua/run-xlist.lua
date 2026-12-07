#!/usr/bin/env lua
local xlist = require("xlist")
local v = {1,2,3,4}
local xl = xlist.XList_New()
local y = xlist.XList_AddValue(xl, v, 2)
for i, e in ipairs(y) do
    print(e)
end
local flags = {true, false, true, true}
for i, e in ipairs(xlist.XList_Which(xl, flags)) do
    print(e)
end
-- 0/0 is Lua's NaN - mean skips it, countMissing counts it
print(xlist.XList_Mean(xl, {1.0, 0/0, 4.0}))
print(xlist.XList_CountMissing(xl, {1.0, 0/0, 4.0}))
xlist.XList_Delete(xl)
