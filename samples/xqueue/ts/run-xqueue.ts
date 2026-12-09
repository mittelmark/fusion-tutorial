import { XQueue } from "./xqueue";

const gq = new XQueue();
const q: string[] = ["the", "quick", "brown", "fox"];
console.log(gq.countWords(q));
console.log(gq.front(q));

const iq: number[] = [1, 2, 3, 4];
console.log(gq.sumInt(iq));
const bq: boolean[] = [true, false, true, true];
console.log(gq.countTrue(bq));
// NaN (missing value) - meanDouble skips it
const dq: number[] = [1.0, NaN, 4.0];
console.log(gq.meanDouble(dq));
