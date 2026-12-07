using System;
using System.Collections.Generic;

public class RunXList {
    static public void Main () {
        XList xl = new XList();
        List<int> y = xl.AddValue(new List<int>{1,2,3,4}, 2);
        foreach (int e in y) {
            Console.WriteLine(e);
        }
    }
}
