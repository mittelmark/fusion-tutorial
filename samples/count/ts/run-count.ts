import { Count } from "./count";
// Creating an object of the class which is imported
class Test {
  public main(): void {
    let cnt = new Count();
    cnt.printList();
    console.log("Typescript program finished!");
  }
}
let tst = new Test();
tst.main();
