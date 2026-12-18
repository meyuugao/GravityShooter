/** Одноразовый визуальный эффект, завершающий жизненный цикл после проигрывания анимации. */
class Explosion extends Entity {
    // Константы
    public static final int ANIMATION_FRAME_DELAY = 50; // Интервал кадров анимации взрыва, мс.
    public static final float RENDER_SIZE = 100; // Размер изображения взрыва, пиксели.

    // Внутренние ресурсы
    public final Animator animator; // Одноразовая анимация взрыва.

    public static final float RENDER_SIZE = 100;
    public final Animator animator;

    public Explosion(PApplet app, float x, float y, PImage[] explosionFrames) {
        super(app, x, y, 0, 0);
        state = EntityState.DYING;
        animator = explosionFrames == null ? null : new Animator(app, explosionFrames, ANIMATION_FRAME_DELAY, false);
    }

    @Override
    public void update(float deltaTime) {
        if (animator == null) {
            state = EntityState.DEAD;
            return;
        }

        animator.update();
        if (animator.isFinished()) {
            state = EntityState.DEAD;
        }
    }

    /** Плавно гасит взрыв по мере продвижения одноразовой анимации к последнему кадру. */
    @Override
    public void render() {
        if (animator == null || animator.getCurrentFrame() == null) return;

        app.pushMatrix();
        app.translate(x, y);
        app.imageMode(PConstants.CENTER);

        float progress = animator.getFrameCount() > 1
            ? (float) animator.getFrameIndex() / (animator.getFrameCount() - 1)
            : 1.0f;
        float alpha = 255 * (1.0f - progress);

        app.tint(255, alpha);
        app.image(animator.getCurrentFrame(), 0, 0, RENDER_SIZE, RENDER_SIZE);
        app.noTint();
        app.popMatrix();
    }

    @Override
    public boolean isDead() {
        return state == EntityState.DEAD;
    }

    @Override
    public void takeDamage(int amount) {
    }
}
