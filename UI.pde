String screen = "menu";

class Button {    // Универсальная кнопка
    float x, y, w, h;
    String label;
    boolean hover = false;

    Button(float x, float y, float w, float h, String label) {
        this.x = x; this.y = y; this.w = w; this.h = h; this.label = label;
  }

    boolean isHover() {
        return mouseX > x - w/2 && mouseX < x + w/2 && mouseY > y - h/2 && mouseY < y + h/2; // Область наведения курсора мыши
}

void display() {
    hover = isHover();
    
    if (hover) {    // Подсветка при наведении
        fill(0, 255, 200, 40);
        noStroke();
        rect(x, y, w + 8, h + 8, 12);
    }
    
    // Фон
    noStroke();
    fill(hover ? color(0, 200, 170) : color(30, 40, 60));
    rect(x, y, w, h, 10);
    
    // Рамка
    stroke(0, 255, 200, hover ? 255 : 160);
    strokeWeight(2);
    noFill();
    rect(x, y, w, h, 10);
    
    // Текст
    noStroke();
    fill(hover ? 255 : 200);
    textSize(24);
    text(label, x, y);
  }

    boolean clicked() {
        return isHover();
  }
}

// ---- Кнопки главного меню ----
Button btnModes = new Button(width/2 + 585, height/2 + 200, 300, 60, "Режимы");
Button btnShop  = new Button(width/2 + 585, height/2 + 280, 300, 60, "Магазин");
Button btnExit  = new Button(width/2 + 585, height/2 + 360, 300, 60, "Выход");

// ---- Кнопки экрана режимов ----
Button btnEndless    = new Button(width/2 + 585, height/2 + 200, 300, 60, "Бесконечный забег");
Button btnTraining   = new Button(width/2 + 585, height/2 + 280, 300, 60, "Тренировка");
Button btnBackToMenu = new Button(width + 40, height/2 + 40, 160, 55, "← Назад");

// ---- Кнопки заглушек ----
Button btnBackToModes = new Button(width + 40, height/2 + 40, 160, 55, "← Назад");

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
    textSize(20);
    text("(Скоро здесь будет режим тренировки)", width/2, height/2);
    btnBackToModes.display();
}

void drawShopScreen() {
    background(12, 14, 22);
    drawTitle("МАГАЗИН", height/2 - 100);
    fill(180);
    textSize(20);
    text("(Скоро здесь будет магазин улучшений)", width/2, height/2);
    btnBackToModes.display(); // Из Магазина возвращаемся в Главное меню
}

void drawTitle(String t, float y) {
    fill(0, 255, 200);
    //textAlign(CENTER, CENTER);
    textSize(56);
    text(t, width/2, y);
    
    // Подчёркивание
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
