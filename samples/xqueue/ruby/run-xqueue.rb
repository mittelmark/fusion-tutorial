require './xqueue'
xq = Xqueue.XQueue_New()
q = ["the", "quick", "brown", "fox"]
puts Xqueue.XQueue_CountWords(xq, q)
puts Xqueue.XQueue_Front(xq, q)
Xqueue.XQueue_Delete(xq)
