/**
 * Электрический шар-препятствие. Его положение относительно гравитации
 * определяет, нужно ли игроку прыгнуть или пригнуться.
 */
class ElectricalOrb extends Entity {
    private static final float SPRITE_SIZE_FACTOR = 6.0f;
    private static final float OFFSCREEN_MARGIN = 40;
    private static final int ANIMATION_DELAY = 55;
    private final RunState runState;
    private final Animator animator;

    public ElectricalOrb(PApplet app, float x, float y, RunState runState,
                         float radius, PImage[] animationFrames) {
        super(app, x, y, radius, 1);
        if (radius <= 0) throw new IllegalArgumentException("Orb radius must be positive");
        this.runState = runState;
        animator = animationFrames == null || animationFrames.length == 0
            ? null : new Animator(app, animationFrames, ANIMATION_DELAY);
    }

    @Override
    /** Обновляет анимацию и движение электрического шара. */
    public void update(float deltaTime) {
        if (!participatesInWorld()) return;
        x -= runState.getWorldSpeed() * deltaTime;
        if (animator != null) animator.update();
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
    /** Отрисовывает текущий кадр спрайтовой анимации электрического шара. */
    public void render() {
        if (animator == null || animator.getCurrentFrame() == null) {
            app.pushStyle();
            app.noStroke();
            app.fill(80, 190, 255, 90);
            app.circle(x, y, radius * 2);
            app.popStyle();
            return;
        }
        float size = radius * SPRITE_SIZE_FACTOR;
        app.pushStyle();
        app.imageMode(PConstants.CENTER);
        app.image(animator.getCurrentFrame(), x, y, size, size);
        app.popStyle();
    }
}
