import java.util.ArrayList;
import java.util.Arrays;

public class RunXList {
    public static void main(String[] args) {
        ArrayList<Integer> v = new ArrayList<Integer>(Arrays.asList(1,2,3,4));
        XList xl = new XList();
        ArrayList<Integer> y = xl.addValue(v, 2);
        for (int e : y) {
            System.out.println(e);
        }
        ArrayList<Boolean> flags = new ArrayList<Boolean>(Arrays.asList(true, false, true, true));
        ArrayList<Integer> idx = xl.which(flags);
        for (int e : idx) {
            System.out.println(e);
        }
        // Double.NaN (missing value) - mean skips it, countMissing counts it
        ArrayList<Double> xs = new ArrayList<Double>(Arrays.asList(1.0, Double.NaN, 4.0));
        System.out.println(xl.mean(xs));
        System.out.println(xl.countMissing(xs));
    }
}
