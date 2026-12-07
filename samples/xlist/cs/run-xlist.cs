using System;
using System.Collections.Generic;
using System.Globalization;

public class RunXList {
    static public void Main () {
        XList xl = new XList();
        List<int> y = xl.AddValue(new List<int>{1,2,3,4}, 2);
        foreach (int e in y) {
            Console.WriteLine(e);
        }
        List<bool> flags = new List<bool>{true, false, true, true};
        List<int> idx = xl.Which(flags);
        foreach (int e in idx) {
            Console.WriteLine(e);
        }
        // .NET prints doubles with the OS culture (2,5 on de_DE) - the
        // other targets always print 2.5, so pin the invariant culture here
        // double.NaN (missing value) - Mean skips it, CountMissing counts it
        List<double> xs = new List<double>{1.0, double.NaN, 4.0};
        Console.WriteLine(xl.Mean(xs).ToString(CultureInfo.InvariantCulture));
        Console.WriteLine(xl.CountMissing(xs));
    }
}
