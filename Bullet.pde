class Bullet extends Entity {
    final BulletOwner owner;

    Bullet(float x, float y, float vx, float vy, BulletOwner owner) {
        super(x, y, 5, 1);

        this.vx = vx;
        this.vy = vy;
        this.owner = owner;
    }

    void update(float deltaTime) {
        x += vx * deltaTime;
        y += vy * deltaTime;
    }

    boolean isOffScreen() {
        return x < -60 || x > width + 60 || y < -60 || y > height + 60;
    }

    void render() {
        noStroke();
        fill(owner == BulletOwner.PLAYER ? color(120, 220, 255) : color(255, 110, 80));
        circle(x, y, radius * 2);
    }
}
