class Example {
    public static void main(String[] args) {
        /* A multiline
           comment */
        int a = -1;
        boolean flag;
        flag = !(a < 0) || (a <= 2 && a != 3);
        if (a == -1)
            if (flag) a = a + 1;
            else a = 0;
        { boolean temp = true; flag = temp == flag; }
        { int temp = 4; a = temp; }
    }
}
