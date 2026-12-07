import xlist

xl = xlist.XList()
v = [1,2,3,4]
y = xl.add_value(v,2)
for e in y:
    print(e)
flags = [True, False, True, True]
for e in xl.which(flags):
    print(e)
# float("nan") (missing value) - mean skips it, count_missing counts it
xs = [1.0, float("nan"), 4.0]
print(xl.mean(xs))
print(xl.count_missing(xs))
