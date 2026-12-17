class GravitySphere extends Entity {
    final float ROTATION_SPEED = 2.2f;
    float spin;

    GravitySphere(float x, float y) {
        super(x, y, 16, 1);
        spin = random(TWO_PI);
    }

    void update(float deltaTime) {
        x -= worldSpeed * deltaTime;
        spin += ROTATION_SPEED * deltaTime;
    }

    /** Помечает сферу использованной, чтобы мир удалил её при очистке сущностей. */
    void use() {
        alive = false;
    }

    void render() {
        if (gravitySphereSprite != null) {
            noStroke();
            fill(120, 180, 255, 70);
            circle(x, y, radius * 3.2f);
            float size = radius * 2.6f;

            pushMatrix();
            translate(x, y);
            rotate(spin);
            imageMode(CENTER);
            image(gravitySphereSprite, 0, 0, size, size);
            popMatrix();
            return;
        }

        noStroke();
        fill(150, 120, 255);
        ellipse(x, y, radius * 2, radius * 2);

        noFill();
        stroke(190, 170, 255, 110);
        strokeWeight(3);
        ellipse(x, y, radius * 2 + 12, radius * 2 + 12);
        noStroke();
    }
}
