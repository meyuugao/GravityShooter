class TrailParticle {
    final float x;
    final float y;
    final float size;
    float age = 0;
    final float lifetime = 0.35f;
    final float SIZE_REDUCTION_FACTOR = 0.4f;
    final color c;

    TrailParticle(float x, float y, float size, color c) {
        this.x = x;
        this.y = y;
        this.size = size;
        this.c = c;
    }

    void update(float dt) {
        age += dt;
    }

    boolean isDead() {
        return age >= lifetime;
    }

    /** Уменьшает размер и прозрачность частицы пропорционально прошедшей доле её жизни. */
    void render() {
        float progress = age / lifetime;
        float alpha = 255 * (1.0f - progress);
        float currentSize = size * (1.0f - progress * SIZE_REDUCTION_FACTOR);

        noStroke();
        fill(red(c), green(c), blue(c), alpha);
        rect(x, y, currentSize, currentSize);
    }
}
