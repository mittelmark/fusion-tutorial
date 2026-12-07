#!/usr/bin/env python3
import xlist

v = [1,2,3,4]
xl = xlist.XList_New()
y = xlist.XList_AddValue(xl, v, 2)
for e in y:
    print(e)
idx = xlist.XList_Which(xl, [True, False, True, True])
for e in idx:
    print(e)
# float("nan") (missing value) - mean skips it, countMissing counts it
print(xlist.XList_Mean(xl, [1.0, float("nan"), 4.0]))
print(xlist.XList_CountMissing(xl, [1.0, float("nan"), 4.0]))
xlist.XList_Delete(xl)
