class Star {
    float x, y;
    float size;
    float speed;
    float brightness;

    Star(PApplet app, float logicalWidth, float logicalHeight) {
        this.x = app.random(logicalWidth);
        this.y = app.random(logicalHeight);
        this.size = app.random(1.0f, 2.5f);
        this.speed = app.random(15, 55);      // медленнее мира (220) — фон «глубже»
        this.brightness = app.random(90, 220); // от тусклых до почти белых
    }
}
