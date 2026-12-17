class Bullet extends Entity {
    static final float BULLET_RADIUS = 5;
    static final float OFFSCREEN_MARGIN = 60;
    final BulletOwner owner;

    Bullet(float x, float y, float vx, float vy, BulletOwner owner) {
        super(x, y, BULLET_RADIUS, 1);
        this.vx = vx;
        this.vy = vy;
        this.owner = owner;
    }

    void update(float deltaTime) {
        x += vx * deltaTime;
        y += vy * deltaTime;
    }

    boolean isOffScreen() {
        return x < -OFFSCREEN_MARGIN || x > width + OFFSCREEN_MARGIN
            || y < -OFFSCREEN_MARGIN || y > height + OFFSCREEN_MARGIN;
    }

    void render() {
        noStroke();
        fill(owner == BulletOwner.PLAYER ? color(120, 220, 255) : color(255, 110, 80));
        circle(x, y, radius * 2);
    }
}
