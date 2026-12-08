import { XQueue } from "./xqueue";

const gq = new XQueue();
const q: string[] = ["the", "quick", "brown", "fox"];
console.log(gq.countWords(q));
console.log(gq.front(q));
