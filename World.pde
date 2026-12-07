class World {
    void draw() {
        noStroke();
        fill(35, 43, 55);

        rect(width / 2, CEILING_Y / 2, width, CEILING_Y);
        rect(width / 2, (FLOOR_Y + height) / 2, width, height - FLOOR_Y);

        stroke(100, 180, 220);
        strokeWeight(4);

        line(0, CEILING_Y, width, CEILING_Y);
        line(0, FLOOR_Y, width, FLOOR_Y);
    }
}
