import processing.sound.*;    // Подключение библиотеки для изменения громкости

String screen = "menu";    // Из других окон в Меню
String settingsReturnScreen = "menu";    // Из Меню в игру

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
Button btnModes = new Button(width * 6.4, height/2 + 200, 300, 60, "Режимы");
Button btnShop  = new Button(width * 6.4, height/2 + 280, 300, 60, "Магазин");
Button btnExit  = new Button(width * 6.4, height/2 + 360, 300, 60, "Выход");

// ---- Кнопки экрана режимов ----
Button btnEndless       = new Button(width * 6.4, height/2 + 200, 300, 60, "Бесконечный забег");
Button btnTraining      = new Button(width * 6.4, height/2 + 280, 300, 60, "Тренировка");
Button btnBackToMenu    = new Button(width + 40, height/2 + 40, 160, 55, "← Назад");
Button btnExitFromPause = new Button(width * 6.4, height/2 + 500, 300, 60, "Выход из игры");

// ---- Кнопки заглушек ----
Button btnBackToModes = new Button(width + 40, height/2 + 40, 160, 55, "← Назад");

// ================== РИСОВАНИЕ ЭКРАНОВ ==================
void drawMenu() {
    background(12, 14, 22);
    drawTitle("GRAVITY SHOOTER", height/2 - 220);
    btnModes.display();
    btnShop.display();
    btnExit.display();
    drawGearIconAtDefault();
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
    textSize(56);
    text(t, width/2, y);
    
    // Подчёркивание
    stroke(0, 255, 200, 120);
    strokeWeight(2);
    line(width/2 - 200, y + 40, width/2 + 200, y + 40);
    noStroke();
}

void drawSettingsScreen() {
    background(12, 14, 22);
    drawTitle("НАСТРОЙКИ", height * 0.15);
    
    // Слайдеры
    float cx   = width/2;
    float y    = height * 0.32;
    float rowH = height * 0.09;
    
    // ---- Яркость ----
    drawSliderRow("Яркость", brightnessLevel, cx, y);
    y += rowH;
    
    // ---- Громкость ----
    drawSliderRow("Громкость", volumeLevel, cx, y);
    y += rowH * 1.2;
    
    // ---- Размер окна ----
    fill(200);
    textSize(height * 0.028);
    text("Размер окна: " + presetNames[currentPreset], cx, y);
    y += rowH * 0.7;
    
    // 5 кнопок-пресетов в ряд (или в 2 ряда, если узко)
    drawPresetButtons(cx, y);
    
    // Кнопка Назад
    btnBackToMenu.display();
    
    // Кнопка "Выход из игры" - только если пришли из игры
    if (settingsReturnScreen.equals("game")) {
        btnExitFromPause.display();
    }
}

// ================== ОБРАБОТКА КЛИКОВ ==================
void handleMenuClick() {
    if (btnModes.clicked())    { screen = "modes"; }
    if (btnShop.clicked())     { screen = "shop"; }
    if (gearHover()) {
        settingsReturnScreen = "menu";
        screen = "settings";
    }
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

// ================== РИСОВАНИЕ ИКОНКИ НАСТРОЕК ==================
void drawGearIcon(float cx, float cy, float r, boolean hover) {
    pushStyle();      // Сохраняем настройки стиля (цвета, толщину линий)
    pushMatrix();     // Сохраняем систему координат
    rectMode(CENTER); // Гарантируем, что всё рисуется от центра
    translate(cx, cy);

    // Параметры шестерёнки
    int teeth = 8;
    float outerR = r;    // Внешний радиус (кончик зубца)
    float innerR = r * 0.75;    // Внутренний радиус (впадина между зубцами)
    float toothWidthOuter = r * 0.3;    // Ширина кончика зубца
    float toothWidthInner = r * 0.45;    // Ширина основания зубца (трапеция)

    // Цвета
    color mainColor = hover ? color(0, 255, 200) : color(200);
    color darkColor = color(15, 20, 30); 

    // --- Рисуем зубцы (выпуклые трапеции) ---
    fill(mainColor);
    stroke(0, 255, 200, 120);
    strokeWeight(r * 0.20); 
     strokeJoin(ROUND);
     
    for (int i = 0; i < teeth; i++) {
        float angle = TWO_PI / teeth * i - HALF_PI;    // -HALF_PI чтобы первый зубец смотрел вверх
        
        pushMatrix();
        rotate(angle);

        beginShape();
        
        vertex(-toothWidthInner, -innerR);    // Левое основание
        
        vertex(-toothWidthOuter / 1, -outerR);    // Левый верхний угол (выпуклость)
        
        // Правый верхний угол (выпуклость) - соединяем дугой для скругления
        bezierVertex(
            -toothWidthOuter / 2, -outerR - r * 0.1,    // точка 1
             toothWidthOuter / 10, -outerR - r * 0.1,    // точка 2
             toothWidthOuter / 5, -outerR    // конечная точка
        );
        
        vertex(toothWidthOuter / 1, -innerR);    // Правое основание
        
        endShape(CLOSE);
        popMatrix();
    }

    // --- Основное тело шестерёнки ---
    noStroke();
    fill(mainColor);
    circle(0, 0, innerR * 2.2);    // Чуть больше внутреннего радиуса, чтобы перекрыть основания зубцов

    // --- Центральное отверстие ---
    noStroke();
    fill(darkColor);
    circle(0, 0, innerR * 1);

    popMatrix();
    popStyle();
}

// Хитбокс иконки - квадрат/круг вокруг неё
boolean gearHover() {
    return dist(mouseX, mouseY, gearX(), gearY()) < gearR() + 10;
}

// ---- Настройки ----
float brightnessLevel = 1.0;   // 0.3 … 1.0
float volumeLevel     = 0.7;   // 0.0 … 1.0

// Пресеты размеров окна (4 популярных + текущий 1280x720)
int[][] windowPresets = {
    {1280, 720},   // текущий
    {1920, 1080},  // Full HD
    {1366, 768},   // ноутбук
    {1600, 900},   // HD+
    {2560, 1440}   // QHD
};

String[] presetNames = {"1280×720", "1920×1080", "1366×768", "1600×900", "2560×1440"};
int currentPreset = 0;

// ---- Слайдер (яркость/громкость) ----
float sliderW() { return width * 0.4; }
float sliderH() { return height * 0.018; }

void drawSliderRow(String label, float value, float cx, float y) {
    
    // Подпись
    fill(200);
    textSize(height * 0.028);
    text(label, cx, y - height * 0.035);
    
    // Дорожка
    float sw = sliderW();
    float sh = sliderH();
    noStroke();
    fill(40, 50, 70);
    rect(cx, y, sw, sh, sh/2);
    
    // Заполненная часть
    fill(0, 200, 170);
    rect(cx - sw/2 + sw * value / 2, y, sw * value, sh, sh/2);
    
    // Ползунок
    float knobX = cx - sw/2 + sw * value;
    fill(0, 255, 200);
    circle(knobX, y, sh * 2.2);
    
    // Значение в процентах
    fill(150);
    textSize(height * 0.022);
    text(int(value * 100) + "%", cx + sw/2 + width * 0.05, y);
}

// Проверка клика по слайдеру (для mousePressed)
boolean sliderClicked(float cx, float y) {
    float sw = sliderW();
    float sh = sliderH();
    
    return mouseX > cx - sw/2 && mouseX < cx + sw/2
        && mouseY > y - sh && mouseY < y + sh;
}

// Получить значение по клику
float sliderValueAt(float cx) {
    float sw = sliderW();
    return constrain((mouseX - (cx - sw/2)) / sw, 0, 1);
}

// ---- Кнопки-пресеты размера окна ----
void drawPresetButtons(float cx, float y) {
    int n = windowPresets.length;
    float bw = width * 0.16;
    float bh = height * 0.06;
    float gap = width * 0.01;
    float totalW = n * bw + (n - 1) * gap;
    float startX = cx - totalW/2 + bw/2;
    
    for (int i = 0; i < n; i++) {
        float bx = startX + i * (bw + gap);
        boolean hov = mouseX > bx - bw/2 && mouseX < bx + bw/2
            && mouseY > y - bh/2 && mouseY < y + bh/2;
            
        noStroke();
        fill(i == currentPreset ? color(0, 200, 170) : (hov ? color(60, 80, 110) : color(30, 40, 60)));
        rect(bx, y, bw, bh, 8);
        stroke(0, 255, 200, 160);
        strokeWeight(2);
        noFill();
        rect(bx, y, bw, bh, 8);
        noStroke();
        fill(220);
        textSize(height * 0.02);
        text(presetNames[i], bx, y);
    }
}

// ---- Обработка кликов на экране настроек ----
void handleSettingsClick() {
    float cx = width/2;
    float y  = height * 0.32;
    float rowH = height * 0.09;
    
    // Яркость
    if (sliderClicked(cx, y)) {
        brightnessLevel = sliderValueAt(cx);
    }
    y += rowH;
    
    // Громкость
    if (sliderClicked(cx, y)) {
        volumeLevel = sliderValueAt(cx);
    }
    y += rowH * 1.2;
    
    // Пресеты окна
    y += rowH * 0.7;
    
    int n = windowPresets.length;
    float bw = width * 0.16;
    float bh = height * 0.06;
    float gap = width * 0.01;
    float totalW = n * bw + (n - 1) * gap;
    float startX = cx - totalW/2 + bw/2;
    
    for (int i = 0; i < n; i++) {
        float bx = startX + i * (bw + gap);
        if (mouseX > bx - bw/2 && mouseX < bx + bw/2
            && mouseY > y - bh/2 && mouseY < y + bh/2) {
            currentPreset = i;
            surface.setSize(windowPresets[i][0], windowPresets[i][1]);
        }
    }
    
    // Кнопка "Назад"
    if (btnBackToMenu.clicked()) {
    if (settingsReturnScreen.equals("game")) {
        // Возврат в игру
        paused = false;
        screen = "game";
    } else {
        screen = "menu";    // Возврат в главное меню
    }
}
    
    // Кнопка "Выход из игры" — только на паузе
    if (settingsReturnScreen.equals("game") && btnExitFromPause.clicked()) {
        exit();
    }
}

// ---- Яркость экрана ----
void applyBrightness() {
    if (brightnessLevel < 1.0) {
        noStroke();
        fill(0, 0, 0, (1 - brightnessLevel) * 255);
        rect(width/2, height/2, width, height);    // при rectMode(CENTER)
    }
}

float gearX() { return width * 0.5; }
float gearY() { return height * 0.7; }
float gearR() { return 28; }

void drawGearIconAtDefault() {
  drawGearIcon(gearX(), gearY(), gearR(), gearHover());
}
