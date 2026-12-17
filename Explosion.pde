class Explosion extends Entity {
    final int ANIMATION_FRAME_DELAY = 50;
    final float RENDER_SIZE = 100;
    final Animator animator;

    Explosion(float x, float y) {
        super(x, y, 0, 0);
        this.alive = false;
        animator = explosionFrames == null ? null : new Animator(explosionFrames, ANIMATION_FRAME_DELAY, false);
    }

    @Override
    void update(float deltaTime) {
        if (animator != null) {
            animator.update();
        }
    }

    /** Плавно гасит взрыв по мере продвижения одноразовой анимации к последнему кадру. */
    @Override
    void render() {
        if (animator == null || animator.getCurrentFrame() == null) return;

        pushMatrix();
        translate(x, y);
        imageMode(CENTER);

        float progress = animator.frames.length > 1
            ? (float) animator.frameIndex / (animator.frames.length - 1)
            : 1.0f;
        float alpha = 255 * (1.0f - progress);

        tint(255, alpha);
        image(animator.getCurrentFrame(), 0, 0, RENDER_SIZE, RENDER_SIZE);
        noTint();
        popMatrix();
    }

    @Override
    boolean isDead() {
        return animator == null || animator.isFinished();
    }

    @Override
    void takeDamage(int amount) {
    }
}
