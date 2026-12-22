/** Подбираемый временный бонус, движущийся вместе с окружением. */
class BuffPickup {
    float x;
    float y;
    final float radius = 15;
    final BuffType type;
    private final PApplet app;

    BuffPickup(PApplet app, float x, float y, BuffType type) {
        this.app = app;
        this.x = x;
        this.y = y;
        this.type = type;
    }

    void update(float dt, float worldSpeed) {
        x -= worldSpeed * dt;
    }

    void render() {
        app.pushStyle();
        app.noStroke();
        int c = type == BuffType.HEALTH ? app.color(45, 210, 115)
            : type == BuffType.TRIPLE_SHOT ? app.color(180, 90, 255)
            : app.color(50, 190, 235);
        app.fill(c, 55);
        app.circle(x, y, 42);
        app.fill(c);
        app.circle(x, y, radius * 2);
        app.fill(255);
        app.textAlign(PConstants.CENTER, PConstants.CENTER);
        app.textSize(15);
        String symbol = type == BuffType.HEALTH ? "+" : type == BuffType.TRIPLE_SHOT ? "✦" : "◷";
        app.text(symbol, x, y - 1);
        app.popStyle();
    }
}
