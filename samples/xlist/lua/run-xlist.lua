#!/usr/bin/env lua
local xlist = require("xlist")
local v = {1,2,3,4}
local xl = xlist.XList_New()
local y = xlist.XList_AddValue(xl, v, 2)
for i, e in ipairs(y) do
    print(e)
end
xlist.XList_Delete(xl)
