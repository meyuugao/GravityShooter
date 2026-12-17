/** Направление действия гравитации. */
public enum Direction {
    UP(-1),
    DOWN(1);

    /** Знак ускорения по вертикальной оси. */
    public final int value;

    private Direction(int value) {
        this.value = value;
    }
}
