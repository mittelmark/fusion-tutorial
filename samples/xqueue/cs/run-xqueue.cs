using System;
using System.Collections.Generic;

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
    }
}
