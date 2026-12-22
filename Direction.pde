/** Направление действия гравитации. */
public enum Direction {
    UP(-1),
    DOWN(1);

    /** Знак ускорения по вертикальной оси. */
    public final int value; // Знак ускорения по вертикальной оси: -1 вверх, +1 вниз.

    private Direction(int value) {

        this.value = value;

    }
}
