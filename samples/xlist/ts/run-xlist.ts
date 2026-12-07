import { XList } from "./xlist";

const xl = new XList();
const v: number[] = [1,2,3,4];
const y: number[] = xl.addValue(v, 2);
for (const e of y) {
    console.log(e);
}
