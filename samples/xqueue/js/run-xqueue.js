/* -*- javascript -*- */

const { XQueue } = require('./xqueue.js');

const gq = new XQueue();
const q = ["the", "quick", "brown", "fox"];
console.log(gq.countWords(q));
console.log(gq.front(q));

const iq = [1, 2, 3, 4];
console.log(gq.sumInt(iq));
const bq = [true, false, true, true];
console.log(gq.countTrue(bq));
// NaN (missing value) - meanDouble skips it
const dq = [1.0, NaN, 4.0];
console.log(gq.meanDouble(dq));
