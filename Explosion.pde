class Explosion extends Entity {
    Animator animator;

    Explosion(float x, float y) {
        super(x, y, 0, 0);
        this.alive = false; // Пули не могут попасть во взрыв
        
        if (explosionFrames != null) {
            // 50 мс задержка, false = без цикла
            animator = new Animator(explosionFrames, 50, false); 
        }
    }

    @Override
    void update(float deltaTime) {
        if (animator != null) {
            animator.update();
        }
    }

    @Override
    void render() {
        if (animator != null && animator.getCurrentFrame() != null) {
            pushMatrix();
            translate(x, y);
            imageMode(CENTER);

            float progress = 0;
            if (animator.frames != null && animator.frames.length > 1) {

                progress = (float) animator.frameIndex / (animator.frames.length - 1);
            } else {
                progress = 1.0;
            }
            
            float alpha = 255 * (1.0 - progress);
            

            tint(255, alpha); 

            image(animator.getCurrentFrame(), 0, 0, 100, 100); 
            
            noTint(); 
            
            popMatrix();
        }
    }

    @Override
    boolean isDead() {
        return animator == null || animator.isFinished();
    }

    @Override
    void takeDamage(int amount) {
    }
}
