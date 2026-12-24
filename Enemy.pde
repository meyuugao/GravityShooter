/**
 * Общий контракт противника: здоровье, анимация уничтожения и единое представление.
 * Конкретные типы задают собственное поведение в update().
 */
abstract class Enemy extends MovingEntity {
    private static final float DYING_FALL_SPEED = 150; // Скорость падения после уничтожения, пиксели/с.
    private Animator animator; // Текущая анимация движения или уничтожения.
    private final Animator deathAnimator; // Одноразовая анимация уничтожения.

    protected Enemy(PApplet app, float x, float y, float radius, int hp,
                    float vx, float vy, PImage[] frames, PImage[] deathFrames) {
        super(app, x, y, radius, hp, vx, vy);
        animator = frames == null ? null : new Animator(app, frames, 100);
        deathAnimator = deathFrames == null ? null : new Animator(app, deathFrames, 80, false);
    }

    @Override
    protected void onDying() {
        if (deathAnimator == null) {
            finishDying();
            return;
        }
        animator = deathAnimator;
        animator.reset();
    }

    /** Обновляет общую анимацию; true означает, что поведение живого противника обновлять не нужно. */
    protected final boolean updateDeath(float deltaTime) {
        if (state == EntityState.DEAD) return true;
        if (state == EntityState.DYING) {
            if (animator != null) animator.update();
            y += DYING_FALL_SPEED * deltaTime;
            if (animator == null || animator.isFinished()) finishDying();
            return true;
        }
        if (animator != null) animator.update();
        return false;
    }

    @Override
    /** Отрисовывает текущий кадр анимации противника. */
    public final void render() {
        app.noStroke();
        if (animator != null && animator.getCurrentFrame() != null) {
            app.pushMatrix();
            app.translate(x, y);
            app.imageMode(PConstants.CENTER);
            if (state == EntityState.DYING) {
                float progress = deathAnimator != null && deathAnimator.getFrameCount() > 1
                    ? (float) deathAnimator.getFrameIndex() / (deathAnimator.getFrameCount() - 1)
                    : 1.0f;
                app.tint(255, 255 * (1.0f - progress));
            }
            app.image(animator.getCurrentFrame(), 0, 0, radius * 4, radius * 4);
            app.noTint();
            app.popMatrix();
        } else {
            app.fill(255, 90, 90);
            app.ellipse(x, y, radius * 2, radius * 2);
        }
    }
}
