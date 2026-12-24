/** Подбираемый объект, позволяющий игроку изменить направление гравитации. */
class GravitySphere extends Entity {
    // Константы
    private static final float ROTATION_SPEED = 2.2f; // Скорость вращения спрайта, рад/с.

    // Внешние зависимости
    private final RunState runState; // Состояние забега для получения скорости мира.
    private final PImage sprite; // Изображение сферы; null включает геометрическую заглушку.

    // Внутреннее состояние
    private float spin; // Текущий угол вращения спрайта, рад.

    public GravitySphere(PApplet app, float x, float y, RunState runState, PImage sprite) {
        super(app, x, y, 16, 1);
        this.runState = runState;
        this.sprite = sprite;
        spin = app.random(PApplet.TWO_PI);
    }

    /** Обновляет состояние и перемещение гравитационной сферы. */
    public void update(float deltaTime) {
        if (!participatesInWorld()) return;

        x -= runState.getWorldSpeed() * deltaTime;
        spin += ROTATION_SPEED * deltaTime;

        if (isOffScreen()) beginDying();
    }

    /** Проверяет, покинула ли сфера игровую область. */
    public boolean isOffScreen() {
        return x + radius < 0;
    }

    /** Помечает сферу использованной, чтобы мир удалил её при очистке сущностей. */
    public void use() {
        beginDying();
    }

    /** Отрисовывает гравитационную сферу. */
    public void render() {
        if (sprite != null) {
            app.noStroke();
            app.fill(120, 180, 255, 70);
            app.circle(x, y, radius * 3.2f);
            float size = radius * 2.6f;

            app.pushMatrix();
            app.translate(x, y);
            app.rotate(spin);
            app.imageMode(PConstants.CENTER);
            app.image(sprite, 0, 0, size, size);
            app.popMatrix();
            return;
        }

        app.noStroke();
        app.fill(150, 120, 255);
        app.ellipse(x, y, radius * 2, radius * 2);

        app.noFill();
        app.stroke(190, 170, 255, 110);
        app.strokeWeight(3);
        app.ellipse(x, y, radius * 2 + 12, radius * 2 + 12);
        app.noStroke();
    }
}
