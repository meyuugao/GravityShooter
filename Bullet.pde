class Bullet extends Entity {
    final boolean fromPlayer; //Чья пуля: игрок или враг

    Bullet(float x, float y, float vx, float vy, boolean fromPlayer) {
        super(x, y, 5, 1);

        this.vx = vx;
        this.vy = vy;
        this.fromPlayer = fromPlayer;
    }

    void update(float deltaTime) { //Пуля летит по прямой
        x += vx * deltaTime;
        y += vy * deltaTime;
    }

    boolean isOffScreen() { //Улетела за пределы экрана
        return x < -60 || x > width + 60 || y < -60 || y > height + 60;
    }

    void render() { //Временный вид — шарик, спрайта пока нет
        noStroke();
        fill(fromPlayer ? color(120, 220, 255) : color(255, 110, 80));
        circle(x, y, radius * 2);
    }
}
