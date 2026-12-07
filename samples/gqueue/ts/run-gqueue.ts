import { GQueue } from "./gqueue";

const gq = new GQueue();
const q: string[] = ["the", "quick", "brown", "fox"];
console.log(gq.countWords(q));
console.log(gq.front(q));
