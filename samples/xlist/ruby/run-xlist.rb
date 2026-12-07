require './xlist'
xl = Xlist.XList_New()
y = Xlist.XList_AddValue(xl, [1,2,3,4], 2)
y.each { |e| puts e }
Xlist.XList_Delete(xl)
