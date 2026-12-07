import { XList } from "./xlist";

const xl = new XList();
const v: number[] = [1,2,3,4];
const y: number[] = xl.addValue(v, 2);
for (const e of y) {
    console.log(e);
}
const flags: boolean[] = [true, false, true, true];
const idx: number[] = xl.which(flags);
for (const e of idx) {
    console.log(e);
}
// NaN (missing value) - mean skips it, countMissing counts it
const xs: number[] = [1.0, NaN, 4.0];
console.log(xl.mean(xs));
console.log(xl.countMissing(xs));
