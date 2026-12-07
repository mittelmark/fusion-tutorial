/* -*- javascript -*- */

const { XList } = require('./xlist.js');

const xl = new XList();
const y = xl.addValue([1,2,3,4], 2);
for (const e of y) {
    console.log(e);
}
const flags = [true, false, true, true];
const idx = xl.which(flags);
for (const e of idx) {
    console.log(e);
}
// NaN (missing value) - mean skips it, countMissing counts it
const xs = [1.0, NaN, 4.0];
console.log(xl.mean(xs));
console.log(xl.countMissing(xs));
