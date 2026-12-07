xlist
xl = XList_New();
y = XList_AddValue(xl, [1,2,3,4], 2);
fprintf('%d\n', y);
idx = XList_Which(xl, [true, false, true, true]);
fprintf('%d\n', idx);
% NaN - mean skips it, countMissing counts it
fprintf('%g\n%g\n', XList_Mean(xl, [1.0, NaN, 4.0]), ...
                     XList_CountMissing(xl, [1.0, NaN, 4.0]));
XList_Delete(xl);
