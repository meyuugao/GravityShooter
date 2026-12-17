/** Снаряд, движущийся по заданному вектору и принадлежащий одной из сторон конфликта. */
class Bullet extends Entity {
    public static final float BULLET_RADIUS = 5;
    public static final float OFFSCREEN_MARGIN = 60;
    public final BulletOwner owner;

    public Bullet(PApplet app, float x, float y, float vx, float vy, BulletOwner owner) {
        super(app, x, y, BULLET_RADIUS, 1);
        this.vx = vx;
        this.vy = vy;
        this.owner = owner;
    }

    public void update(float deltaTime) {
        x += vx * deltaTime;
        y += vy * deltaTime;
    }

    public boolean isOffScreen() {
        return x < -OFFSCREEN_MARGIN || x > app.width + OFFSCREEN_MARGIN
            || y < -OFFSCREEN_MARGIN || y > app.height + OFFSCREEN_MARGIN;
    }

    public void render() {
        app.noStroke();
        app.fill(owner == BulletOwner.PLAYER ? app.color(120, 220, 255) : app.color(255, 110, 80));
        app.circle(x, y, radius * 2);
    }
}
