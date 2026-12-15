class TrailParticle {
    float x, y;
    float size;
    float age = 0;
    float lifetime = 0.35;   // время жизни (секунды) — 0.35 ≈ как в GD
    color c;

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

    void render() {
        // Прогресс от 0 до 1
        float t = age / lifetime;

        // Альфа: 255 → 0
        float alpha = 255 * (1.0 - t);

        // Размер слегка уменьшается к концу жизни
        float currentSize = size * (1.0 - t * 0.4);

        noStroke();
        fill(red(c), green(c), blue(c), alpha);
        rect(x, y, currentSize, currentSize);
    }
}
