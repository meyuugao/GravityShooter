// ================== GLOBAL ==================
Player player;
ArrayList<Enemy> enemies = new ArrayList<Enemy>();
ArrayList<Bullet> bullets = new ArrayList<Bullet>();
ArrayList<Node> nodes = new ArrayList<Node>();
ArrayList<Pickup> pickups = new ArrayList<Pickup>();

float worldSpeed;         // скорость скролла мира (пикс/кадр)
float distance;           // пройденная дистанция в "метрах"
int score = 0;
int combo = 1;
int lives = 3;
float comboTimer = 0;

boolean gameOver = false;
boolean paused = false;

// Геометрия коридора
float floorY, ceilY;

// Спавн
float spawnTimerEnemy = 0;
float spawnTimerNode = 0;
float spawnTimerHole = 0;
float spawnTimerPickup = 0;

// Для визуального скролла пола/потолка
float scrollOffset = 0;

// ================== SETUP ==================
void setup() {
  size(1280, 720);
  smooth(4);
  floorY = height - 120;
  ceilY  = 120;
  screen = "menu";
  resetGame();
}

void resetGame() {
  player = new Player(200, floorY);
  enemies.clear();
  bullets.clear();
  nodes.clear();
  pickups.clear();
  worldSpeed = 6;
  distance = 0;
  score = 0;
  combo = 1;
  lives = 3;
  comboTimer = 0;
  gameOver = false;
  spawnTimerEnemy = 60;
  spawnTimerNode = 90;
  spawnTimerHole = 0;
  spawnTimerPickup = 300;
}

// ================== DRAW ==================
void draw() {
  if (screen.equals("menu"))     { drawMenu(); return; }
  if (screen.equals("modes"))    { drawModesScreen(); return; }
  if (screen.equals("training")) { drawTrainingScreen(); return; }
  if (screen.equals("shop"))     { drawShopScreen(); return; }
  
  background(12, 14, 22);

  if (gameOver) { drawGameOver(); return; }

  // ---- Мир движется ----
  worldSpeed = 6 + distance * 0.0015;   // ускорение со временем
  worldSpeed = constrain(worldSpeed, 6, 22);
  distance += worldSpeed * 0.05;        // "метры"
  scrollOffset += worldSpeed;

  // ---- Обновления ----
  updateNodes();
  updateEnemies();
  updateBullets();
  updatePickups();
  player.update();

  // ---- Спавн ----
  spawnLogic();

  // ---- Комбо-таймер ----
  if (comboTimer > 0) { comboTimer--; }
  else { combo = 1; }

  // ---- Отрисовка ----
  drawCorridor();
  for (Node n : nodes) n.display();
  for (Pickup p : pickups) p.display();
  for (Enemy e : enemies) e.display();
  for (Bullet b : bullets) b.display();
  player.display();

  drawHUD();

  // Начисление очков за дистанцию
  score += (int)(worldSpeed * 0.02);
}

// ================== СПАВН ==================
void spawnLogic() {
  spawnTimerEnemy--;
  if (spawnTimerEnemy <= 0) {
    spawnEnemy();
    float base = map(distance, 0, 3000, 90, 28);
    spawnTimerEnemy = random(base * 0.7, base * 1.3);
  }

  spawnTimerNode--;
  if (spawnTimerNode <= 0) {
    spawnNodePair();
    spawnTimerNode = random(140, 220);
  }

  spawnTimerPickup--;
  if (spawnTimerPickup <= 0) {
    spawnPickup();
    spawnTimerPickup = random(500, 800);
  }
}

void spawnEnemy() {
  float y;
  if (random(1) < 0.5) y = floorY - 30;
  else y = ceilY + 30;
  enemies.add(new Enemy(width + 60, y));
}

void spawnNodePair() {
  // нод на полу и нод на потолке в одной X-зоне
  float x = width + 40;
  nodes.add(new Node(x, floorY + 15, "floor"));
  nodes.add(new Node(x, ceilY - 15, "ceiling"));
}

void spawnPickup() {
  float y = random(1) < 0.5 ? floorY - 40 : ceilY + 40;
  int type = (int) random(3); // 0 heal, 1 triple, 2 slow
  pickups.add(new Pickup(width + 50, y, type));
}

// ================== ОБНОВЛЕНИЯ ==================
void updateNodes() {
  for (int i = nodes.size()-1; i >= 0; i--) {
    Node n = nodes.get(i);
    n.x -= worldSpeed;
    if (n.x < -50) nodes.remove(i);
  }
}

void updateEnemies() {
  for (int i = enemies.size()-1; i >= 0; i--) {
    Enemy e = enemies.get(i);
    e.update();
    if (e.x < -80 || e.dead) { enemies.remove(i); continue; }
    if (e.hits(player)) {
      player.hit();
      enemies.remove(i);
    }
  }
}

void updateBullets() {
  for (int i = bullets.size()-1; i >= 0; i--) {
    Bullet b = bullets.get(i);
    b.update();
    if (b.x < -20 || b.x > width + 20 || b.y < -20 || b.y > height + 20) {
      bullets.remove(i);
      continue;
    }
    for (Enemy e : enemies) {
      if (e.alive() && dist(b.x, b.y, e.x, e.y) < e.r + b.r) {
        e.dead = true;
        b.life = 0;
        registerKill();
        break;
      }
    }
  }
}

void updatePickups() {
  for (int i = pickups.size()-1; i >= 0; i--) {
    Pickup p = pickups.get(i);
    p.x -= worldSpeed;
    if (p.x < -50) { pickups.remove(i); continue; }
    if (dist(p.x, p.y, player.x, player.y) < 35) {
      p.applyEffect();
      pickups.remove(i);
    }
  }
}

void registerKill() {
  combo++;
  comboTimer = 180; // 3 сек
  int add = 25 * combo;
  score += add;
}

// ================== ВВОД ==================
void mousePressed() {
  // --- Экраны меню ---
  if (screen.equals("menu"))     { handleMenuClick(); return; }
  if (screen.equals("modes"))    { handleModesClick(); return; }
  if (screen.equals("training")) { handleTrainingClick(); return; }
  if (screen.equals("shop"))     { handleShopClick(); return; }

  // --- Игровой экран ---
  if (gameOver) {
    if (mouseButton == LEFT) { resetGame(); }  // перезапуск
    if (mouseButton == RIGHT) { resetGame(); screen = "menu"; }
    return;
  }

  if (mouseButton == LEFT) {
    player.shootAt(mouseX, mouseY);
  }
  if (mouseButton == RIGHT) {
    for (Node n : nodes) {
      if (dist(mouseX, mouseY, n.x, n.y) < n.r + 6) {
        player.switchGravity();
        break;
      }
    }
  }
}

// ================== ОТРИСОВКА ==================
void drawCorridor() {
  // Фон
  noStroke();
  fill(20, 24, 36);
  rect(0, 0, width, ceilY);
  fill(18, 20, 30);
  rect(0, floorY, width, height - floorY);

  // Техно-полосы
  stroke(60, 80, 120, 180);
  strokeWeight(2);
  float off = scrollOffset % 80;
  for (float x = -off; x < width; x += 80) {
    line(x, floorY - 5, x + 40, floorY - 5);
    line(x, ceilY + 5, x + 40, ceilY + 5);
  }

  // Границы коридора
  stroke(0, 200, 255, 180);
  strokeWeight(4);
  line(0, floorY, width, floorY);
  line(0, ceilY, width, ceilY);
  noStroke();
}

void drawHUD() {
  fill(255);
  textAlign(LEFT, TOP);
  textSize(20);
  text("SCORE: " + score, 20, 20);
  text("DIST: " + nf(distance, 1, 1) + " m", 20, 50);
  text("COMBO x" + combo, 20, 80);

  // жизни
  for (int i = 0; i < 3; i++) {
    fill(i < lives ? color(0, 255, 180) : color(80));
    circle(width - 40 - i*35, 35, 20);
  }

  // скорость
  fill(120, 180, 255);
  textSize(16);
  text("SPEED: " + nf(worldSpeed, 1, 1), width - 170, 70);
}

void drawGameOver() {
  background(0, 0, 0, 220);
  fill(255, 60, 80);
  textAlign(CENTER, CENTER);
  textSize(64);
  text("GAME OVER", width/2, height/2 - 120);

  fill(255);
  textSize(28);
  text("Дистанция: " + nf(distance, 1, 1) + " m", width/2, height/2 - 30);
  text("Очки: " + score, width/2, height/2 + 10);
  
  textSize(20);
  fill(180);
  textAlign(CENTER, CENTER);
  text("ЛКМ — новый забег   |   ПКМ — в главное меню", width/2, height/2 + 140);
}
