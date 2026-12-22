/** Снаряд, движущийся по заданному вектору и принадлежащий одной из сторон конфликта. */
class Bullet extends MovingEntity {
    // Константы
    public static final float BULLET_RADIUS = 5; // Радиус снаряда, пиксели.
    public static final float OFFSCREEN_MARGIN = 60; // Допуск за границей экрана перед удалением, пиксели.

    // Неизменяемые параметры
    public final BulletOwner owner; // Сторона, выпустившая снаряд.

    public Bullet(PApplet app, float x, float y, float vx, float vy, BulletOwner owner) {
        super(app, x, y, BULLET_RADIUS, 1, vx, vy);
        this.owner = owner;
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
        app.noStroke();
        app.fill(owner == BulletOwner.PLAYER ? app.color(120, 220, 255) : app.color(255, 110, 80));
        app.circle(x, y, radius * 2);
    }
}
