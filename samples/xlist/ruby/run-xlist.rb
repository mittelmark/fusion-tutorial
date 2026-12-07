require './xlist'
xl = Xlist.XList_New()
y = Xlist.XList_AddValue(xl, [1,2,3,4], 2)
y.each { |e| puts e }
idx = Xlist.XList_Which(xl, [true, false, true, true])
idx.each { |e| puts e }
# Float::NAN - mean skips it, countMissing counts it
puts Xlist.XList_Mean(xl, [1.0, Float::NAN, 4.0])
puts Xlist.XList_CountMissing(xl, [1.0, Float::NAN, 4.0])
Xlist.XList_Delete(xl)
