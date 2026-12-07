import gqueue

# GQueue.fu transpiles Queue<string> to a native container; Python uses
# collections.deque.
from collections import deque

q = gqueue.GQueue()
d = deque(["the", "quick", "brown", "fox"])
print(q.count_words(d))
print(q.front(d))
