/** Снаряд, движущийся по заданному вектору и принадлежащий одной из сторон конфликта. */
class Bullet extends MovingEntity {
    // Константы
    public static final float BULLET_RADIUS = 5;      // Радиус для коллизий, пиксели.
    public static final float OFFSCREEN_MARGIN = 60;  // Допуск за границей экрана перед удалением.
    private static final float SPRITE_SIZE = 40;      // Визуальный размер спрайта пули, пиксели.

    // Неизменяемые параметры
    public final BulletOwner owner;
    private final PImage sprite;                      // Спрайт пули; null → геометрическая заглушка.

    public Bullet(PApplet app, float x, float y, float vx, float vy,
                  BulletOwner owner, PImage sprite) {
        super(app, x, y, BULLET_RADIUS, 1, vx, vy);
        this.owner = owner;
        this.sprite = sprite;
    }

    public void update(float deltaTime) {
        if (!participatesInWorld()) return;

        x += vx * deltaTime;
        y += vy * deltaTime;

        if (isOffScreen()) beginDying();
    }

    public boolean isOffScreen() {
        return x < -OFFSCREEN_MARGIN || x > ((GravityShooter) app).logicalWidth() + OFFSCREEN_MARGIN
            || y < -OFFSCREEN_MARGIN || y > ((GravityShooter) app).logicalHeight() + OFFSCREEN_MARGIN;
    }

    public void render() {
    if (sprite != null) {
        app.pushMatrix();
        app.pushStyle();
        app.translate(x, y);

        app.noStroke();
        app.fill(owner == BulletOwner.PLAYER ? app.color(120, 200, 255, 70)
                                              : app.color(255, 110, 80, 70));
        app.circle(0, 0, SPRITE_SIZE * 1.1f);
        app.rotate(atan2(vy, vx) + PI);
        app.imageMode(PConstants.CENTER);
        app.image(sprite, 0, 0, SPRITE_SIZE, SPRITE_SIZE);

        app.popStyle();
        app.popMatrix();
        return;
    }

    app.noStroke();
    app.fill(owner == BulletOwner.PLAYER ? app.color(120, 220, 255) : app.color(255, 110, 80));
    app.circle(x, y, radius * 2);
}
}
/** Сторона, выпустившая снаряд. */
public enum BulletOwner {
    PLAYER,
    ENEMY
}
public enum ConfirmAction {
    NONE,
    EXIT,
    MENU
}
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
