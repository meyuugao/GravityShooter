/** Подбираемый временный бонус, движущийся вместе с окружением. */
class BuffPickup {
    final float radius = 15;

    private final PApplet app;
    final BuffType type;

    float x;
    float y;

    BuffPickup(PApplet app, float x, float y, BuffType type) {
        this.app = app;
        this.x = x;
        this.y = y;
        this.type = type;
    }

    void update(float deltaTime, float worldSpeed) {
        x -= worldSpeed * deltaTime;
    }

    void render() {
        app.pushStyle();
        app.noStroke();

        int color = type == BuffType.HEALTH
            ? app.color(45, 210, 115)
            : type == BuffType.TRIPLE_SHOT
                ? app.color(180, 90, 255)
                : app.color(50, 190, 235);

        app.fill(color, 55);
        app.circle(x, y, 42);
        app.fill(color);
        app.circle(x, y, radius * 2);

        app.fill(255);
        app.textAlign(PConstants.CENTER, PConstants.CENTER);
        app.textSize(15);

        String symbol = type == BuffType.HEALTH
            ? "+"
            : type == BuffType.TRIPLE_SHOT ? "✦" : "◷";
        app.text(symbol, x, y - 1);

        app.popStyle();
    }
}
