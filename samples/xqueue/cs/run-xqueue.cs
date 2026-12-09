using System;
using System.Collections.Generic;
using System.Globalization;

public class RunGQueue {
    static public void Main () {
        XQueue gq = new XQueue();
        // the C# target's Queue<string> - elements are value strings
        Queue<string> q = new Queue<string>();
        q.Enqueue("the");
        q.Enqueue("quick");
        q.Enqueue("brown");
        q.Enqueue("fox");
        Console.WriteLine(gq.CountWords(q));
        Console.WriteLine(gq.Front(q));

        // Queue<T> has no collection initializer - build it from an array
        Queue<int> iq = new Queue<int>(new int[]{1,2,3,4});
        Console.WriteLine(gq.SumInt(iq));
        Queue<bool> bq = new Queue<bool>(new bool[]{true, false, true, true});
        Console.WriteLine(gq.CountTrue(bq));
        // .NET prints doubles with the OS culture (2,5 on de_DE) - the
        // other targets always print 2.5, so pin the invariant culture here
        // double.NaN (missing value) - MeanDouble skips it
        Queue<double> dq = new Queue<double>(new double[]{1.0, double.NaN, 4.0});
        Console.WriteLine(gq.MeanDouble(dq).ToString(CultureInfo.InvariantCulture));
    }
}
