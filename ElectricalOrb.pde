/**
 * Электрический шар-препятствие. Его положение относительно гравитации
 * определяет, нужно ли игроку прыгнуть или пригнуться.
 */
class ElectricalOrb extends Entity {
    private static final float GLOW_DIAMETER_FACTOR = 2.8f;
    private static final float INNER_GLOW_DIAMETER_FACTOR = 2.2f;
    private static final float OFFSCREEN_MARGIN = 40;
    private final RunState runState;
    private float phase;

    public ElectricalOrb(PApplet app, float x, float y, RunState runState, float radius) {
        super(app, x, y, radius, 1);
        if (radius <= 0) throw new IllegalArgumentException("Orb radius must be positive");
        this.runState = runState;
        phase = app.random(PConstants.TWO_PI);
    }

    @Override
    /** Обновляет анимацию и движение электрического шара. */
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
    /** Отрисовывает электрический шар и его визуальные эффекты. */
    public void render() {
        float pulse = 0.88f + 0.12f * sin(phase);
        app.noStroke();
        app.fill(80, 190, 255, 35);
        app.circle(x, y, radius * GLOW_DIAMETER_FACTOR * pulse);
        app.fill(90, 210, 255, 95);
        app.circle(x, y, radius * INNER_GLOW_DIAMETER_FACTOR * pulse);
        app.fill(215, 250, 255);
        app.circle(x, y, radius * 2.0f);

        app.stroke(180, 245, 255, 230);
        app.strokeWeight(Math.max(2.2f, radius * 0.07f));
        app.noFill();
        app.beginShape();
        app.vertex(x - radius * 0.24f, y - radius * 0.62f);
        app.vertex(x + radius * 0.06f, y - radius * 0.18f);
        app.vertex(x - radius * 0.12f, y + radius * 0.06f);
        app.vertex(x + radius * 0.24f, y + radius * 0.62f);
        app.endShape();
        app.noStroke();
    }
}