class GravitySphere extends Entity {
    float spin = 0;   // угол вращения спрайта

    GravitySphere(float x, float y) {
        super(x, y, 16, 1);
        spin = random(TWO_PI);   // у каждой сферы — свой случайный старт
    }

    void update(float deltaTime) {
        x -= worldSpeed * deltaTime;
        spin += 2.2 * deltaTime;   // медленно вращается (≈0.35 об/сек)
    }

    void use() {           // сфера исчезает после применения
        alive = false;
    }

    void render() {
        if (gravitySphereSprite != null) {
            noStroke();
            fill(120, 180, 255, 70);
            circle(x, y, radius * 3.2);
            float size = radius * 2.6;

            pushMatrix();
            translate(x, y);
            rotate(spin);
            imageMode(CENTER);
            image(gravitySphereSprite, 0, 0, size, size);
            popMatrix();
            return;
        }

        // ▶ Запасной вариант — старый фиолетовый кружок с ореолом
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
