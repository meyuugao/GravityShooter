// ================== UI / ЭКРАНЫ ==================
String screen = "menu";

// Универсальная кнопка
class Button {
  float x, y, w, h;
  String label;
  boolean hover = false;

  Button(float x, float y, float w, float h, String label) {
    this.x = x; this.y = y; this.w = w; this.h = h; this.label = label;
  }

  boolean isHover() {
    return mouseX > x && mouseX < x + w && mouseY > y && mouseY < y + h;
  }

  void display() {
    hover = isHover();
    // подсветка при наведении
    if (hover) {
      fill(0, 255, 200, 40);
      noStroke();
      rect(x - 4, y - 4, w + 8, h + 8, 12);
    }
    // фон
    noStroke();
    fill(hover ? color(0, 200, 170) : color(30, 40, 60));
    rect(x, y, w, h, 10);
    // рамка
    stroke(0, 255, 200, hover ? 255 : 160);
    strokeWeight(2);
    noFill();
    rect(x, y, w, h, 10);
    // текст
    noStroke();
    fill(hover ? 255 : 200);
    textAlign(CENTER, CENTER);
    textSize(24);
    text(label, x + w/2, y + h/2);
  }

  boolean clicked() {
    return isHover();
  }
}

// ---- Кнопки главного меню ----
Button btnModes    = new Button(width/2 + 440, height/2 + 200, 300, 60, "Режимы");
Button btnShop     = new Button(width/2 + 440, height/2 + 280, 300, 60, "Магазин");
Button btnExit     = new Button(width/2 + 440, height/2 + 360, 300, 60, "Выход");

// ---- Кнопки экрана режимов ----
Button btnEndless  = new Button(width/2 + 440, height/2 + 200, 300, 60, "Бесконечный забег");
Button btnTraining = new Button(width/2 + 440, height/2 + 280, 300, 60, "Тренировка");
Button btnBackToMenu = new Button(width - 40, height - 50, 160, 55, "← Назад");

// ---- Кнопки заглушек ----
Button btnBackToModes = new Button(width - 40, height - 50, 160, 55, "← Назад");

// ================== РИСОВАНИЕ ЭКРАНОВ ==================
void drawMenu() {
  background(12, 14, 22);
  drawTitle("GRAVITY SHOOTER", height/2 - 220);
  btnModes.display();
  btnShop.display();
  btnExit.display();
}

void drawModesScreen() {
  background(12, 14, 22);
  drawTitle("ВЫБОР РЕЖИМА", height/2 - 220);
  btnEndless.display();
  btnTraining.display();
  btnBackToMenu.display();
}

void drawTrainingScreen() {
  background(12, 14, 22);
  drawTitle("ТРЕНИРОВКА", height/2 - 100);
  fill(180);
  textAlign(CENTER, CENTER);
  textSize(20);
  text("(Скоро здесь будет режим тренировки)", width/2, height/2);
  btnBackToModes.display();
}

void drawShopScreen() {
  background(12, 14, 22);
  drawTitle("МАГАЗИН", height/2 - 100);
  fill(180);
  textAlign(CENTER, CENTER);
  textSize(20);
  text("(Скоро здесь будет магазин улучшений)", width/2, height/2);
  btnBackToModes.display(); // из магазина возвращаемся в главное меню
}

void drawTitle(String t, float y) {
  fill(0, 255, 200);
  textAlign(CENTER, CENTER);
  textSize(56);
  text(t, width/2, y);
  // подчёркивание
  stroke(0, 255, 200, 120);
  strokeWeight(2);
  line(width/2 - 200, y + 40, width/2 + 200, y + 40);
  noStroke();
}

// ================== ОБРАБОТКА КЛИКОВ ==================
void handleMenuClick() {
  if (btnModes.clicked())    { screen = "modes"; }
  if (btnShop.clicked())     { screen = "shop"; }
  if (btnExit.clicked())     { exit(); }
}

void handleModesClick() {
  if (btnEndless.clicked()) {
    resetGame();
    screen = "game";
  }
  if (btnTraining.clicked()) { screen = "training"; }
  if (btnBackToMenu.clicked()) { screen = "menu"; }
}

void handleTrainingClick() {
  if (btnBackToModes.clicked()) { screen = "modes"; }
}

void handleShopClick() {
  if (btnBackToModes.clicked()) { screen = "menu"; }
}
