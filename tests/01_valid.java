class Demo {
    public static void main(String[] args) {
        // Declarations and arithmetic
        int x = 2 + 3 * 4, y;
        boolean ready = (x >= 10) && true;
        y = (x - 2) / 3;
        if (ready || false) {
            int local = y + 1;
            x = local;
        } else {
            x = 0;
        }
        while (x > 0) {
            x = x - 1;
        }
    }
}
