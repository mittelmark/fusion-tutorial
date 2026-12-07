/* -*- javascript -*- */

const { XList } = require('./xlist.js');

const xl = new XList();
const y = xl.addValue([1,2,3,4], 2);
for (const e of y) {
    console.log(e);
}
