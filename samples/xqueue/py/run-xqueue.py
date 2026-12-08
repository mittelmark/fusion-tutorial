import xqueue

# XQueue.fu transpiles Queue<string> to a native container; Python uses
# collections.deque.
from collections import deque

q = xqueue.XQueue()
d = deque(["the", "quick", "brown", "fox"])
print(q.count_words(d))
print(q.front(d))
