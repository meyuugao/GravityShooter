class GravitySphere extends Entity {
    GravitySphere(float x, float y) {
        super(x, y, 16, 1);
    }

    void update(float deltaTime) {
        x -= worldSpeed * deltaTime; //Сфера едет влево вместе с миром
    }

    void use() { //Сфера исчезает после одного применения
        alive = false;
    }

    void render() {
        noStroke();
        fill(150, 120, 255); //Сиреневое ядро гравитационной сферы

        ellipse(x, y, radius * 2, radius * 2);

        noFill();
        stroke(190, 170, 255, 110); //Ореол вокруг сферы
        strokeWeight(3);

        ellipse(x, y, radius * 2 + 12, radius * 2 + 12);
        noStroke(); //Сбрасываем ореол, чтобы не залипал на других сущностях
    }
}
