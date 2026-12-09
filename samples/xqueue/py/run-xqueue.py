import xqueue

# XQueue.fu transpiles Queue<string> to a native container; Python uses
# collections.deque.
from collections import deque

q = xqueue.XQueue()
d = deque(["the", "quick", "brown", "fox"])
print(q.count_words(d))
print(q.front(d))

iq = deque([1, 2, 3, 4])
print(q.sum_int(iq))
bq = deque([True, False, True, True])
print(q.count_true(bq))
# float("nan") (missing value) - mean_double skips it
dq = deque([1.0, float("nan"), 4.0])
print(q.mean_double(dq))
