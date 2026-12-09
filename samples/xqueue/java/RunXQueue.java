import java.util.ArrayDeque;
import java.util.Arrays;

public class RunXQueue {
    public static void main(String[] args) {
        XQueue gq = new XQueue();
        ArrayDeque<String> q = new ArrayDeque<String>();
        q.add("the");
        q.add("quick");
        q.add("brown");
        q.add("fox");
        System.out.println(gq.countWords(q));
        System.out.println(gq.front(q));

        ArrayDeque<Integer> iq = new ArrayDeque<Integer>(Arrays.asList(1,2,3,4));
        System.out.println(gq.sumInt(iq));
        ArrayDeque<Boolean> bq = new ArrayDeque<Boolean>(Arrays.asList(true, false, true, true));
        System.out.println(gq.countTrue(bq));
        // Double.NaN (missing value) - meanDouble skips it
        ArrayDeque<Double> dq = new ArrayDeque<Double>(Arrays.asList(1.0, Double.NaN, 4.0));
        System.out.println(gq.meanDouble(dq));
    }
}
