/** Неподвижная частица визуального следа игрока с ограниченным временем жизни. */
class TrailParticle {
    // Константы
    public static final float LIFETIME = 0.35f; // Время жизни частицы, с.
    public static final float SIZE_REDUCTION_FACTOR = 0.4f; // Доля исходного размера, теряемая к концу жизни.

    // Внешние зависимости
    private final PApplet app; // Контекст Processing для отрисовки.

    // Неизменяемые параметры частицы
    public final float x; // Координата частицы по горизонтали, пиксели.
    public final float y; // Координата частицы по вертикали, пиксели.
    public final float size; // Начальный размер частицы, пиксели.
    public final color c; // Исходный цвет частицы.

    // Внутреннее состояние
    private float age = 0; // Возраст частицы с момента создания, с.

    public static final float LIFETIME = 0.35f;
    public static final float SIZE_REDUCTION_FACTOR = 0.4f;

    private final PApplet app;
    public final float x;
    public final float y;
    public final float size;
    public final color c;

    private float age = 0;

    public TrailParticle(PApplet app, float x, float y, float size, color c) {
        this.app = app;
        this.x = x;
        this.y = y;
        this.size = size;
        this.c = c;
    }

    public void update(float dt) {
        age += dt;
    }

    public boolean isDead() {
        return age >= LIFETIME;
    }

    /** Уменьшает размер и прозрачность частицы пропорционально прошедшей доле её жизни. */
    public void render() {
        float progress = age / LIFETIME;
        float alpha = 255 * (1.0f - progress);
        float currentSize = size * (1.0f - progress * SIZE_REDUCTION_FACTOR);

        app.noStroke();
        app.fill(app.red(c), app.green(c), app.blue(c), alpha);
        app.rect(x, y, currentSize, currentSize);
    }
}
