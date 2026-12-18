/** Декоративный элемент фона с независимой скоростью параллаксного перемещения. */
class Prop {
    // Внешние зависимости
    private final PApplet app; // Контекст Processing для отрисовки.
    private final RunState runState; // Состояние забега для получения скорости мира.

    // Неизменяемые параметры отображения
    public final float y; // Координата объекта по вертикали, пиксели.
    public final float w; // Ширина объекта, пиксели.
    public final float h; // Высота объекта, пиксели.
    public final float parallax; // Доля скорости мира для эффекта параллакса.
    public final PImage sprite; // Изображение декоративного объекта.
    public final boolean flipY; // Нужно ли отразить изображение по вертикали.
    public final boolean isFar; // Относится ли объект к приглушённому дальнему плану.

    // Изменяемое состояние
    public float x; // Координата центра объекта по горизонтали, пиксели.

    private final PApplet app;
    public final float y;
    public final float w;
    public final float h;
    public final float parallax;
    public final PImage sprite;
    public final boolean flipY;
    public final boolean isFar;
    private final RunState runState;

    public float x;

    public Prop(PApplet app, float x, float y, PImage sprite, float w, float h,
         float parallax, boolean flipY, boolean isFar, RunState runState) {
        this.app = app;
        this.runState = runState;
        this.x = x; this.y = y;
        this.sprite = sprite;
        this.w = w; this.h = h;
        this.parallax = parallax;
        this.flipY = flipY;
        this.isFar = isFar;
    }

    public void update(float deltaTime) {
        x -= runState.getWorldSpeed() * parallax * deltaTime;
    }

    public boolean isOffScreen() {
        return x + w / 2 < 0;
    }

    /** Отражает потолочные элементы и приглушает дальний план, сбрасывая app.tint после отрисовки. */
    public void render() {
        if (sprite == null) return;

        app.pushMatrix();
        app.translate(x, y);
        if (flipY) app.scale(1, -1);       // свисает с потолка вниз
        if (isFar) app.tint(150);          // приглушённый дальний план
        app.imageMode(PConstants.CENTER);
        app.image(sprite, 0, 0, w, h);
        app.noTint();                       // обязательно сбросить
        app.popMatrix();
    }
}
