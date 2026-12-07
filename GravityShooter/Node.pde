class Node {
  float x, y, r = 18;
  String side; // "floor" / "ceiling"
  boolean active = true;
  int pulse = 0;

  Node(float x, float y, String side) {
    this.x = x; this.y = y; this.side = side;
  }

  void display() {
    x -= 0; // движение уже сделано в updateNodes
    pulse++;
    float glow = 8 + sin(pulse * 0.1) * 4;

    pushMatrix();
    translate(x, y);
    noStroke();
    // внешнее свечение
    for (int i = 3; i >= 0; i--) {
      fill(0, 255, 200, 30);
      circle(0, 0, r*2 + glow + i*6);
    }
    // ядро
    fill(0, 255, 200);
    circle(0, 0, r*2);
    fill(10, 30, 30);
    circle(0, 0, r*1.1);
    popMatrix();
  }
}
