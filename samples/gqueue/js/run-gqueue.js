/* -*- javascript -*- */

const { GQueue } = require('./gqueue.js');

const gq = new GQueue();
const q = ["the", "quick", "brown", "fox"];
console.log(gq.countWords(q));
console.log(gq.front(q));
