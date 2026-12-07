class Bullet {
  float x, y, vx, vy, r = 5;
  int life = 120;
  boolean enemyBullet;

  Bullet(float x, float y, float angle) {
    this(x, y, angle, false);
  }

  Bullet(float x, float y, float angle, boolean enemyBullet) {
    this.x = x; this.y = y;
    this.enemyBullet = enemyBullet;
    float speed = enemyBullet ? 7 : 16;
    vx = cos(angle) * speed;
    vy = sin(angle) * speed;
  }

  void update() {
    x += vx;
    y += vy;
    // вражеские пули движутся и со скроллом мира
    if (enemyBullet) x -= worldSpeed * 0.0; // мир уже движется в updateEnemies
    life--;
  }

  void display() {
    noStroke();
    if (enemyBullet) fill(255, 100, 100);
    else fill(120, 255, 255);
    circle(x, y, r*2);
  }
}
