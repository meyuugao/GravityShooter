/** Направление действия гравитации. */
public enum Direction {
    public UP(-1),
    public DOWN(1);

    /** Знак ускорения по вертикальной оси. */
    public final int value;

    private Direction(int value) {
        this.value = value;
    }
}
