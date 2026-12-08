/* -*- javascript -*- */

const { XQueue } = require('./xqueue.js');

const gq = new XQueue();
const q = ["the", "quick", "brown", "fox"];
console.log(gq.countWords(q));
console.log(gq.front(q));
