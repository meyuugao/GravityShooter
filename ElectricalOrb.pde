/**
 * Электрический шар-препятствие. Его положение относительно гравитации
 * определяет, нужно ли игроку прыгнуть или пригнуться.
 */
class ElectricalOrb extends Entity {
    private static final float GLOW_SIZE = 3.8f;
    private static final float OFFSCREEN_MARGIN = 40;
    private final RunState runState;
    private float phase;

    public ElectricalOrb(PApplet app, float x, float y, RunState runState) {
        super(app, x, y, 12, 1);
        this.runState = runState;
        phase = app.random(PConstants.TWO_PI);
    }

    @Override
    public void update(float deltaTime) {
        if (!participatesInWorld()) return;
        x -= runState.getWorldSpeed() * deltaTime;
        phase += deltaTime * 5.0f;
        if (x < -OFFSCREEN_MARGIN) despawn();
    }

    /** Проверяет пересечение шара с прямоугольником игрока. */
    public boolean overlaps(Player player) {
        float left = player.getX() - Player.BODY_WIDTH / 2;
        float right = player.getX() + Player.BODY_WIDTH / 2;
        float top = player.getY() - player.bodyHeight() / 2;
        float bottom = player.getY() + player.bodyHeight() / 2;

        float closestX = constrain(x, left, right);
        float closestY = constrain(y, top, bottom);
        float dx = x - closestX;
        float dy = y - closestY;
        return dx * dx + dy * dy <= radius * radius;
    }

    @Override
    public void render() {
        float pulse = 0.88f + 0.12f * sin(phase);
        app.noStroke();
        app.fill(80, 190, 255, 35);
        app.circle(x, y, radius * GLOW_SIZE * pulse);
        app.fill(90, 210, 255, 95);
        app.circle(x, y, radius * 2.1f * pulse);
        app.fill(215, 250, 255);
        app.circle(x, y, radius * 0.9f);

        app.stroke(180, 245, 255, 220);
        app.strokeWeight(2.5f);
        app.noFill();
        app.beginShape();
        app.vertex(x - 8, y - 15);
        app.vertex(x + 1, y - 4);
        app.vertex(x - 4, y + 2);
        app.vertex(x + 8, y + 15);
        app.endShape();
        app.noStroke();
    }
}