import java.util.ArrayDeque;

public class RunGQueue {
    public static void main(String[] args) {
        GQueue gq = new GQueue();
        ArrayDeque<String> q = new ArrayDeque<String>();
        q.add("the");
        q.add("quick");
        q.add("brown");
        q.add("fox");
        System.out.println(gq.countWords(q));
        System.out.println(gq.front(q));
    }
}
