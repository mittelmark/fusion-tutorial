xqueue
xq = XQueue_New();
q = {"the", "quick", "brown", "fox"};
printf('%d\n', XQueue_CountWords(xq, q));
printf('%s\n', XQueue_Front(xq, q));
% the iq/bq/dq in-typemaps build the queues from these vectors
printf('%d\n', XQueue_SumInt(xq, [1,2,3,4]));
printf('%d\n', XQueue_CountTrue(xq, [true, false, true, true]));
% NaN - mean skips it, like R's mean(xs, na.rm = TRUE)
printf('%g\n', XQueue_MeanDouble(xq, [1.0, NaN, 4.0]));
XQueue_Delete(xq);
