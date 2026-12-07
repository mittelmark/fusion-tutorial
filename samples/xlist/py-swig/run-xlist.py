#!/usr/bin/env python3
import xlist

v = [1,2,3,4]
xl = xlist.XList_New()
y = xlist.XList_AddValue(xl, v, 2)
for e in y:
    print(e)
xlist.XList_Delete(xl)
