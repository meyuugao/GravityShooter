class Prop {
    float x, y, w, h;
    PImage sprite;
    float parallax;
    boolean flipY;   // перевернуть по вертикали (для потолка)
    boolean isFar;   // дальний план → блёклый

    Prop(float x, float y, PImage sprite, float w, float h,
         float parallax, boolean flipY, boolean isFar) {
        this.x = x; this.y = y;
        this.sprite = sprite;
        this.w = w; this.h = h;
        this.parallax = parallax;
        this.flipY = flipY;
        this.isFar = isFar;
    }

    void update(float deltaTime) {
        x -= worldSpeed * parallax * deltaTime;
    }

    boolean isOffScreen() {
        return x + w / 2 < 0;
    }

    void render() {
        if (sprite == null) return;

        pushMatrix();
        translate(x, y);
        if (flipY) scale(1, -1);       // свисает с потолка вниз
        if (isFar) tint(150);          // приглушённый дальний план
        imageMode(CENTER);
        image(sprite, 0, 0, w, h);
        noTint();                       // обязательно сбросить
        popMatrix();
    }
}
