class Player {
  float x, y;
  float vy = 0;
  float r = 22;
  float gravity = 0.8;
  int direction = 1;       // 1 = вниз (на пол), -1 = вверх (на потолок)
  int invuln = 0;          // кадры неуязвимости
  int tripleTimer = 0;
  int slowTimer = 0;

  Player(float x, float y) { this.x = x; this.y = y; }

  void update() {
    vy += gravity * direction;
    y += vy;

    // Прилипание к полу / потолку
    if (y > floorY) { y = floorY; vy = 0; }
    if (y < ceilY)  { y = ceilY;  vy = 0; }

    if (invuln > 0) invuln--;
    if (tripleTimer > 0) tripleTimer--;
    if (slowTimer > 0) slowTimer--;
  }

  void switchGravity() {
    direction *= -1;
    vy = 0;
    // слегка отталкиваем от поверхности для эффекта
    vy = 4 * direction;
  }

  void shootAt(float tx, float ty) {
    float ang = atan2(ty - y, tx - x);
    if (tripleTimer > 0) {
      bullets.add(new Bullet(x, y, ang - 0.18));
      bullets.add(new Bullet(x, y, ang));
      bullets.add(new Bullet(x, y, ang + 0.18));
    } else {
      bullets.add(new Bullet(x, y, ang));
    }
  }

  void hit() {
    if (invuln > 0) return;
    lives--;
    combo = 1;
    comboTimer = 0;
    invuln = 90;
    if (lives <= 0) gameOver = true;
  }

  void display() {
    pushMatrix();
    translate(x, y);
    // мигание при неуязвимости
    if (invuln > 0 && frameCount % 10 < 5) { popMatrix(); return; }

    // тело
    noStroke();
    fill(60, 200, 255);
    circle(0, 0, r*2);
    // "визор"
    fill(10, 20, 40);
    arc(0, -2, r*1.4, r*1.4, PI + 0.4, TWO_PI - 0.4);
    // направление гравитации — маленькая стрелка
    stroke(0, 255, 180);
    strokeWeight(3);
    line(0, 0, 0, 12 * direction);
    noStroke();
    popMatrix();

    // индикатор усиления
    if (tripleTimer > 0) {
      fill(255, 200, 0, 180);
      textAlign(CENTER, BOTTOM);
      textSize(12);
      text("TRIPLE", x, y - 40);
    }
  }
}
