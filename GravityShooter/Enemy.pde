class Enemy {
  float x, y, r = 22;
  boolean dead = false;
  int shootTimer;
  int type; // 0 = простой дрон, 1 = стреляющий

  Enemy(float x, float y) {
    this.x = x;
    this.y = y;
    type = random(1) < 0.6 ? 1 : 0;
    shootTimer = (int) random(60, 140);
  }

  void update() {
    x -= worldSpeed;
    if (type == 1) {
      shootTimer--;
      if (shootTimer <= 0) {
        float ang = atan2(player.y - y, player.x - x);
        bullets.add(new Bullet(x, y, ang, true));
        shootTimer = (int) random(90, 160);
      }
    }
  }

  boolean alive() { return !dead; }

  boolean hits(Player p) {
    return dist(x, y, p.x, p.y) < r + p.r;
  }

  void display() {
    pushMatrix();
    translate(x, y);
    noStroke();
    fill(255, 80, 100);
    circle(0, 0, r*2);
    fill(30);
    circle(0, 0, r*1.2);
    // "глаз"
    fill(255, 220, 0);
    circle(6, 0, 8);
    popMatrix();
  }
}
