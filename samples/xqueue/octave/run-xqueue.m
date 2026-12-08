xqueue
xq = XQueue_New();
q = {"the", "quick", "brown", "fox"};
printf('%d\n', XQueue_CountWords(xq, q));
printf('%s\n', XQueue_Front(xq, q));
XQueue_Delete(xq);
