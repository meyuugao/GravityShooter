class Obstacle {
    float x; //Центр стены по X
    float y; //Центр стены по Y
    float w; //Толщина стены
    float h; //Высота стены


    Obstacle(float x, float y, float w, float h) {
        this.x = x;
        this.y = y;
        this.w = w;
        this.h = h;
    }

    void update(float deltaTime) {
        x -= worldSpeed * deltaTime; //Стена едет влево вместе с миром
    }

    boolean overlaps(Player p) { //Наложение прямоугольника стены и прямоугольника игрока
        float px = p.x - p.BODY_WIDTH / 2;
        float py = p.y - p.bodyHeight() / 2;

        return px < x + w / 2 && px + p.BODY_WIDTH > x - w / 2
            && py < y + h / 2 && py + p.bodyHeight() > y - h / 2;
    }

    boolean isOffScreen() { //Стена полностью уехала за левый край
        return x + w / 2 < 0;
    }

    void render() {
        noStroke();
        fill(110, 85, 60); //Ржаво-коричневый силуэт стены на фоне пола

        rect(x, y, w, h);
    }
}
