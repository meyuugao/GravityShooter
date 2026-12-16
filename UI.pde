import processing.sound.*;    // Подключение библиотеки для изменения громкости

String screen = "menu";    // Переход из других окон в Меню
String settingsReturnScreen = "menu";    // Переход из Меню в игру

String confirmAction = "";   // Окно для подтверждения выхода в Главное меня и из игры

class Button {    // Универсальная кнопка
    float rx, ry;    // центр в долях (0..1)
    float rw, rh;    // размеры в долях (0..1)
    String label;
    boolean hover = false;

    Button(float rx, float ry, float rw, float rh, String label) {
        this.rx = rx; this.ry = ry; this.rw = rw; this.rh = rh; this.label = label;
    }

    float x() { return rx * width; }
    float y() { return ry * height; }
    float w() { return rw * width; }
    float h() { return rh * height; }
    
    // Область наведения курсора мыши
    boolean isHover() {
        return mouseX > x() - w()/2 && mouseX < x() + w()/2
            && mouseY > y() - h()/2 && mouseY < y() + h()/2;
}

void display() {
    hover = isHover();
    
    // Подсветка при наведении
    if (hover) {
        fill(0, 255, 200, 40);
        noStroke();
        rect(x(), y(), w() + 8, h() + 8, 12);
    }
    
    // Фон
    noStroke();
    fill(hover ? color(0, 200, 170) : color(30, 40, 60));
    rect(x(), y(), w(), h(), 10);
    
    // Рамка
    stroke(0, 255, 200, hover ? 255 : 160);
    strokeWeight(2);
    noFill();
    rect(x(), y(), w(), h(), 10);
    
    // Текст
    noStroke();
    fill(hover ? 255 : 200);
    textSize(h() * 0.4);    // Шрифт = 40% высоты кнопки
    textAlign(CENTER, CENTER);
    text(label, x(), y());
  }

    boolean clicked() { return isHover(); }
}

// ---- Кнопки главного меню ----
Button btnModes = new Button(0.5, 0.38, 0.25, 0.08, "Режимы");
Button btnShop  = new Button(0.5, 0.48, 0.25, 0.08, "Магазин");
Button btnExit  = new Button(0.5, 0.58, 0.25, 0.08, "Выход");

// ---- Экран режимов ----
Button btnEndless  = new Button(0.5, 0.38, 0.25, 0.08, "Бесконечный забег");
Button btnTraining = new Button(0.5, 0.48, 0.25, 0.08, "Тренировка");

// ---- Назад ----
Button btnBackToMenu  = new Button(0.90, 0.90, 0.13, 0.07, "← Назад");
Button btnBackToModes = new Button(0.90, 0.90, 0.13, 0.07, "← Назад");

// ---- Выход ----
Button btnBackToMainFromPause = new Button(0.50, 0.70, 0.25, 0.08, "В главное меню");
Button btnExitFromPause       = new Button(0.50, 0.894, 0.25, 0.08, "Выход из игры");

// ---- Кнопки подтверждения (рисуются только когда confirmAction не пуст) ----
Button btnConfirmYes = new Button(0.42, 0.58, 0.13, 0.08, "Да");
Button btnConfirmNo  = new Button(0.58, 0.58, 0.13, 0.08, "Нет");

// ================== РИСОВАНИЕ ЭКРАНОВ ==================
void drawMenu() {
    background(12, 14, 22);
    drawTitle("GRAVITY SHOOTER", 0.20);
    btnModes.display();
    btnShop.display();
    btnExit.display();
    drawGearIconAtDefault();
}

void drawModesScreen() {
    background(12, 14, 22);
    drawTitle("ВЫБОР РЕЖИМА", 0.20);
    btnEndless.display();
    btnTraining.display();
    btnBackToMenu.display();
}

void drawTrainingScreen() {
    background(12, 14, 22);
    drawTitle("ТРЕНИРОВКА", 0.20);
    fill(180);
    textSize(20);
    text("(Скоро здесь будет режим тренировки)", width/2, height/2);
    btnBackToModes.display();
}

void drawShopScreen() {
    background(12, 14, 22);
    drawTitle("МАГАЗИН", 0.20);
    fill(180);
    textSize(20);
    text("(Скоро здесь будет магазин улучшений)", width/2, height/2);
    btnBackToModes.display();    // Из Магазина возвращаемся в Главное меню
}

void drawSettingsScreen() {
    background(12, 14, 22);
    drawTitle("НАСТРОЙКИ", 0.15);
    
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

    // Кнопка Назад - только если пришли из главного меню
    if (!settingsReturnScreen.equals("game")) {
        btnBackToMenu.display();
    }

    // Кнопки паузы - только если пришли из игры
    if (settingsReturnScreen.equals("game")) {
        btnBackToMainFromPause.display();
        btnExitFromPause.display();
    }

    // Диалог подтверждения - поверх всего
    if (!confirmAction.equals("")) {
        drawConfirmDialog();
    }
}

void drawTitle(String t, float yFrac) {    // yFrac - доля от height (0..1)
    fill(0, 255, 200);
    textSize(height * 0.08);
    textAlign(CENTER, CENTER);
    text(t, width/2, height * yFrac);
    
    // Подчёркивание
    stroke(0, 255, 200, 120);
    strokeWeight(2);
    float halfW = width * 0.25;
    float yLine = height * yFrac + height * 0.055;
    line(width/2 - halfW, yLine, width/2 + halfW, yLine);
    noStroke();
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
float brightnessLevel = 1.0;   // Яркость экрана
float volumeLevel = 0.7;    // Громкость игры
String activeSlider = "";   // Тащим плавно ползунок Яркости и Громкости 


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
    textAlign(CENTER, CENTER);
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
    // --- Если открыт диалог подтверждения, обрабатываем только его ---
    if (!confirmAction.equals("")) {
        if (btnConfirmYes.clicked()) {
            if (confirmAction.equals("exit")) {
                exit();
            } else if (confirmAction.equals("menu")) {
                paused = false;
                resetGame();
                screen = "menu";
            }
            confirmAction = "";
            return;
        }
        if (btnConfirmNo.clicked()) {
            confirmAction = "";
            return;
        }
        return;   // Клики мимо кнопок диалога игнорируем
    }
    
    float cx = width/2;
    float y  = height * 0.32;
    float rowH = height * 0.09;
    
    // Яркость
    if (sliderClicked(cx, y)) {
        activeSlider = "bright";
        brightnessLevel = sliderValueAt(cx);
    }
    y += rowH;
    
    // Громкость
    if (sliderClicked(cx, y)) {
        activeSlider = "volume";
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
    
    // Кнопка Назад - только если пришли из меню
    if (!settingsReturnScreen.equals("game") && btnBackToMenu.clicked()) {
        screen = "menu";
    }

    // Кнопки паузы
    if (settingsReturnScreen.equals("game")) {
        if (btnBackToMainFromPause.clicked()) {
            confirmAction = "menu";   // открываем подтверждение
        }
        if (btnExitFromPause.clicked()) {
            confirmAction = "exit";   // открываем подтверждение
        }
    }
}

// Обработка плавного перетаскивания ползунка
void mouseDragged() {
    if (!screen.equals("settings")) return;
    if (!confirmAction.equals("")) return;   // диалог открыт — не тащим

    float cx = width/2;

    if (activeSlider.equals("bright")) {
        brightnessLevel = sliderValueAt(cx);
    } else if (activeSlider.equals("volume")) {
        volumeLevel = sliderValueAt(cx);
        //applyVolume();
    }
}

void mouseReleased() {
    activeSlider = "";    // Не тащим ползунок
}

// ---- Яркость экрана ----
void applyBrightness() {
    float b = constrain(brightnessLevel, 0.25, 1.0);
    if (b < 1.0) {
        float darkness = pow(1 - b, 0.6);    // Нелинейная кривая - эффект сильнее
        noStroke();
        fill(0, 0, 0, darkness * 255);
        rect(width/2, height/2, width, height);
    }
}

// ---- Настройка звука ----
/*void applyVolume() {
    footstepSound.amp(volumeLevel);
    explosionSound.amp(volumeLevel);
}*/

// Расположение иконки Настроек на экране
float gearX() { return width * 0.5; }
float gearY() { return height * 0.70; }
float gearR() { return height * 0.04; }

void drawGearIconAtDefault() {
  drawGearIcon(gearX(), gearY(), gearR(), gearHover());
}

// ---- Экран подтверждения выхода ----
void drawConfirmDialog() {
    // Затемнение всего экрана
    noStroke();
    fill(0, 0, 0, 160);
    rect(width/2, height/2, width, height);    // rectMode(CENTER)

    // Панель
    float pw = width * 0.5;
    float ph = height * 0.32;
    fill(20, 26, 40, 245);
    rect(width/2, height/2, pw, ph, 16);
    stroke(0, 255, 200, 200);
    strokeWeight(2);
    noFill();
    rect(width/2, height/2, pw, ph, 16);
    noStroke();

    // Текст вопроса
    fill(230);
    textAlign(CENTER, CENTER);
    textSize(height * 0.035);
    String question = confirmAction.equals("exit")
        ? "Выйти из игры?"
        : "Выйти в главное меню?\nПрогресс забега будет потерян.";
    text(question, width/2, height/2 - height * 0.05);

    // Кнопки
    btnConfirmYes.display();
    btnConfirmNo.display();
}
