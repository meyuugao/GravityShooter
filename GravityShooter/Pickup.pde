class Pickup {
  float x, y, r = 16;
  int type; // 0 heal, 1 triple, 2 slow
  int pulse = 0;

  Pickup(float x, float y, int type) {
    this.x = x; this.y = y; this.type = type;
  }

  void display() {
    pulse++;
    color c;
    if (type == 0) c = color(80, 255, 120);
    else if (type == 1) c = color(255, 200, 0);
    else c = color(180, 120, 255);

    pushMatrix();
    translate(x, y + sin(pulse * 0.1) * 4);
    noStroke();
    fill(c, 60);
    circle(0, 0, r*2 + 10);
    fill(c);
    circle(0, 0, r*2);
    fill(20);
    textAlign(CENTER, CENTER);
    textSize(14);
    String s = type == 0 ? "+" : (type == 1 ? "x3" : "S");
    text(s, 0, 0);
    popMatrix();
  }

  void applyEffect() {
    if (type == 0) {
      if (lives < 3) lives++;
    } else if (type == 1) {
      player.tripleTimer = 600; // 10 сек
    } else {
      player.slowTimer = 180;
      worldSpeed *= 0.5; // временное замедление мира
    }
  }
}
