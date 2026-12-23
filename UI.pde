// Константы интерфейса
public final int[][] windowPresets = { // Поддерживаемые размеры окна, пиксели.
    {1280, 720},
    {1920, 1080},
    {1366, 768},
    {1600, 900},
    {2560, 1440}
};
public final String[] presetNames = {"1280×720", "1920×1080", "1366×768", "1600×900", "2560×1440"}; // Подписи вариантов разрешения.

// Внутреннее состояние интерфейса
public Screen screen = Screen.MENU; // Текущий отображаемый экран.
public Screen settingsReturnScreen = Screen.MENU; // Экран, на который вернуться после настроек.
public ConfirmAction confirmAction = ConfirmAction.NONE; // Действие, ожидающее подтверждения.
public SettingsSlider activeSlider = SettingsSlider.NONE; // Ползунок, который сейчас перетаскивается.

// Кнопка интерфейса с координатами и размерами, заданными долями окна.
class Button {
    // Неизменяемые параметры кнопки
    public final float rx; // Положение центра по горизонтали относительно ширины окна, доля.
    public final float ry; // Положение центра по вертикали относительно высоты окна, доля.
    public final float rw; // Ширина кнопки относительно ширины окна, доля.
    public final float rh; // Высота кнопки относительно высоты окна, доля.
    public final String label; // Текст на кнопке.

    // Внутреннее состояние отображения
    public boolean hover = false; // Находится ли указатель мыши над кнопкой.

    public Button(float rx, float ry, float rw, float rh, String label) {
        this.rx = rx; this.ry = ry; this.rw = rw; this.rh = rh; this.label = label;
    }

    public float x() { return rx * width; }
    public float y() { return ry * height; }
    public float w() { return rw * width; }
    public float h() { return rh * height; }

    /** Проверяет, находится ли указатель внутри прямоугольника кнопки. */
    public boolean isHover() {
        return mouseX > x() - w()/2 && mouseX < x() + w()/2
            && mouseY > y() - h()/2 && mouseY < y() + h()/2;
    }

    public void display() {
        hover = isHover();

        if (hover) {
            fill(0, 255, 200, 40);
            noStroke();
            rect(x(), y(), w() + 8, h() + 8, 12);
        }

        noStroke();
        fill(hover ? color(0, 200, 170) : color(30, 40, 60));
        rect(x(), y(), w(), h(), 10);

        stroke(0, 255, 200, hover ? 255 : 160);
        strokeWeight(2);
        noFill();
        rect(x(), y(), w(), h(), 10);

        noStroke();
        fill(hover ? 255 : 200);
        textSize(h() * 0.4);
        textAlign(CENTER, CENTER);
        text(label, x(), y());
    }

    public boolean clicked() { return isHover(); }
}

// Неизменяемые кнопки экранов
public final Button btnModes = new Button(0.5, 0.38, 0.25, 0.08, "Режимы"); // Переход к выбору режима.
public final Button btnShop = new Button(0.5, 0.48, 0.25, 0.08, "Магазин"); // Переход в магазин.
public final Button btnExit = new Button(0.5, 0.58, 0.25, 0.08, "Выход"); // Запрос выхода из приложения.
public final Button btnEndless = new Button(0.5, 0.38, 0.25, 0.08, "Бесконечный забег"); // Запуск бесконечного забега.
public final Button btnTraining = new Button(0.5, 0.48, 0.25, 0.08, "Тренировка"); // Переход к тренировке.
public final Button btnBackToMenu = new Button(0.90, 0.90, 0.13, 0.07, "← Назад"); // Возврат в главное меню.
public final Button btnBackToModes = new Button(0.90, 0.90, 0.13, 0.07, "← Назад"); // Возврат к выбору режима.
public final Button btnBackToMainFromPause = new Button(0.50, 0.80, 0.25, 0.08, "В главное меню"); // Выход из паузы в главное меню.
public final Button btnExitFromPause = new Button(0.50, 0.894, 0.25, 0.08, "Выход из игры"); // Выход из приложения из меню паузы.
public final Button btnConfirmYes = new Button(0.42, 0.58, 0.13, 0.08, "Да"); // Подтверждение модального действия.
public final Button btnConfirmNo = new Button(0.58, 0.58, 0.13, 0.08, "Нет"); // Отмена модального действия.

public void drawMenu() {
    background(12, 14, 22);
    drawTitle("GRAVITY SHOOTER", 0.20);
    btnModes.display();
    btnShop.display();
    btnExit.display();
    drawGearIconAtDefault();
}

public void drawModesScreen() {
    background(12, 14, 22);
    drawTitle("ВЫБОР РЕЖИМА", 0.20);
    btnEndless.display();
    btnTraining.display();
    btnBackToMenu.display();
}

public void drawTrainingScreen() {
    background(12, 14, 22);
    drawTitle("ТРЕНИРОВКА", 0.20);
    fill(180);
    textSize(20);
    text("(Скоро здесь будет режим тренировки)", width/2, height/2);
    btnBackToModes.display();
}

public void drawShopScreen() {
    background(12, 14, 22);
    drawTitle("МАГАЗИН", 0.20);
    fill(180);
    textSize(20);
    text("(Скоро здесь будет магазин улучшений)", width/2, height/2);
    btnBackToModes.display();
}

public void drawSettingsScreen() {
    background(12, 14, 22);
    drawTitle("НАСТРОЙКИ", 0.15);

    float cx   = width/2;
    float y    = height * 0.32;
    float rowH = height * 0.09;

    drawSliderRow("Яркость", gameSettings.getBrightness(), cx, y);
    y += rowH;

    drawSliderRow("Громкость", gameSettings.getVolume(), cx, y);
    y += rowH;

    float frameRateValue = (gameSettings.getFrameRate() - 30) / 210.0f;
    drawSliderRow("Частота кадров", frameRateValue, cx, y, gameSettings.getFrameRate() + " FPS");
    y += rowH * 1.2;

    fill(200);
    textSize(height * 0.028);
    text("Размер окна: " + presetNames[gameSettings.getWindowPreset()], cx, y);
    y += rowH * 0.7;

    drawPresetButtons(cx, y);

    if (settingsReturnScreen != Screen.GAME) {
        btnBackToMenu.display();
    }

    if (settingsReturnScreen == Screen.GAME) {
        btnBackToMainFromPause.display();
        btnExitFromPause.display();
    }

    if (confirmAction != ConfirmAction.NONE) {
        drawConfirmDialog();
    }
}

public void drawTitle(String t, float yFrac) {
    fill(0, 255, 200);
    textSize(height * 0.08);
    textAlign(CENTER, CENTER);
    text(t, width/2, height * yFrac);

    stroke(0, 255, 200, 120);
    strokeWeight(2);
    float halfW = width * 0.25;
    float yLine = height * yFrac + height * 0.055;
    line(width/2 - halfW, yLine, width/2 + halfW, yLine);
    noStroke();
}

public void handleMenuClick() {
    if (btnModes.clicked())    { screen = Screen.MODES; }
    if (btnShop.clicked())     { screen = Screen.SHOP; }
    if (gearHover()) {
        settingsReturnScreen = Screen.MENU;
        screen = Screen.SETTINGS;
    }
    if (btnExit.clicked())     { exit(); }
}

public void handleModesClick() {
    if (btnEndless.clicked()) {
        resetGame();
        screen = Screen.GAME;
    }
    if (btnTraining.clicked()) { screen = Screen.TRAINING; }
    if (btnBackToMenu.clicked()) { screen = Screen.MENU; }
}

public void handleTrainingClick() {
    if (btnBackToModes.clicked()) { screen = Screen.MODES; }
}

public void handleShopClick() {
    if (btnBackToModes.clicked()) { screen = Screen.MODES; }
}

/**
 * Строит шестерёнку из трапециевидных зубцов, затем перекрывает их основания
 * кругом, формируя цельный силуэт.
 */
public void drawGearIcon(float cx, float cy, float r, boolean hover) {
    pushStyle();
    pushMatrix();
    rectMode(CENTER);
    translate(cx, cy);

    int teeth = 8;
    float outerR = r;
    float innerR = r * 0.75;
    float toothWidthOuter = r * 0.3;
    float toothWidthInner = r * 0.45;

    color mainColor = hover ? color(0, 255, 200) : color(200);
    color darkColor = color(15, 20, 30);

    fill(mainColor);
    stroke(0, 255, 200, 120);
    strokeWeight(r * 0.20);
    strokeJoin(ROUND);
    for (int i = 0; i < teeth; i++) {
        float angle = TWO_PI / teeth * i - HALF_PI;

        pushMatrix();
        rotate(angle);
        beginShape();

        vertex(-toothWidthInner, -innerR);
        vertex(-toothWidthOuter / 1, -outerR);

        bezierVertex(
            -toothWidthOuter / 2, -outerR - r * 0.1,
             toothWidthOuter / 10, -outerR - r * 0.1,
             toothWidthOuter / 5, -outerR
        );

        vertex(toothWidthOuter / 1, -innerR);

        endShape(CLOSE);
        popMatrix();
    }

    noStroke();
    fill(mainColor);
    circle(0, 0, innerR * 2.2);

    noStroke();
    fill(darkColor);
    circle(0, 0, innerR * 1);

    popMatrix();
    popStyle();
}

public boolean gearHover() {
    return dist(mouseX, mouseY, gearX(), gearY()) < gearR() + 10;
}

public float sliderW() { return width * 0.4; }
public float sliderH() { return height * 0.018; }

public void drawSliderRow(String label, float value, float cx, float y) {
    drawSliderRow(label, value, cx, y, int(value * 100) + "%");
}

public void drawSliderRow(String label, float value, float cx, float y, String valueLabel) {

    fill(200);
    textAlign(CENTER, CENTER);
    textSize(height * 0.028);
    text(label, cx, y - height * 0.035);

    float sw = sliderW();
    float sh = sliderH();
    noStroke();
    fill(40, 50, 70);
    rect(cx, y, sw, sh, sh/2);

    fill(0, 200, 170);
    rect(cx - sw/2 + sw * value / 2, y, sw * value, sh, sh/2);

    float knobX = cx - sw/2 + sw * value;
    fill(0, 255, 200);
    circle(knobX, y, sh * 2.2);

    fill(150);
    textSize(height * 0.022);
    text(valueLabel, cx + sw/2 + width * 0.05, y);
}

public boolean sliderClicked(float cx, float y) {
    float sw = sliderW();
    float sh = sliderH();

    return mouseX > cx - sw/2 && mouseX < cx + sw/2
        && mouseY > y - sh && mouseY < y + sh;
}

public float sliderValueAt(float cx) {
    float sw = sliderW();
    return constrain((mouseX - (cx - sw/2)) / sw, 0, 1);
}

public void drawPresetButtons(float cx, float y) {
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
        fill(i == gameSettings.getWindowPreset() ? color(0, 200, 170) : (hov ? color(60, 80, 110) : color(30, 40, 60)));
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

public void handleSettingsClick() {
    if (confirmAction != ConfirmAction.NONE) {
        if (btnConfirmYes.clicked()) {
            if (confirmAction == ConfirmAction.EXIT) {
                exit();
            } else if (confirmAction == ConfirmAction.MENU) {
                resetGame();
                screen = Screen.MENU;
            }
            confirmAction = ConfirmAction.NONE;
            return;
        }
        if (btnConfirmNo.clicked()) {
            confirmAction = ConfirmAction.NONE;
            return;
        }
        return;
    }

    float cx = width/2;
    float y  = height * 0.32;
    float rowH = height * 0.09;

    if (sliderClicked(cx, y)) {
        activeSlider = SettingsSlider.BRIGHTNESS;
        gameSettings.setBrightness(sliderValueAt(cx));
    }
    y += rowH;

    if (sliderClicked(cx, y)) {
        activeSlider = SettingsSlider.VOLUME;
        gameSettings.setVolume(sliderValueAt(cx));
        audio.applyVolume();
    }
    y += rowH;

    if (sliderClicked(cx, y)) {
        activeSlider = SettingsSlider.FRAME_RATE;
        gameSettings.setFrameRate(30 + round(sliderValueAt(cx) * 210));
    }
    y += rowH * 1.2;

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
            gameSettings.setWindowPreset(i);
            surface.setSize(windowPresets[i][0], windowPresets[i][1]);
            gameSettings.save();
        }
    }

    if (settingsReturnScreen != Screen.GAME && btnBackToMenu.clicked()) {
        screen = Screen.MENU;
    }

    if (settingsReturnScreen == Screen.GAME) {
        if (btnBackToMainFromPause.clicked()) {
            confirmAction = ConfirmAction.MENU;
        }
        if (btnExitFromPause.clicked()) {
            confirmAction = ConfirmAction.EXIT;
        }
    }
}

public void mouseDragged() {
    if (screen != Screen.SETTINGS) return;
    if (confirmAction != ConfirmAction.NONE) return;

    float cx = width/2;

    if (activeSlider == SettingsSlider.BRIGHTNESS) {
        gameSettings.setBrightness(sliderValueAt(cx));
    } else if (activeSlider == SettingsSlider.VOLUME) {
        gameSettings.setVolume(sliderValueAt(cx));
        audio.applyVolume();
    } else if (activeSlider == SettingsSlider.FRAME_RATE) {
        gameSettings.setFrameRate(30 + round(sliderValueAt(cx) * 210));
    }
}

public void mouseReleased() {
    if (activeSlider == SettingsSlider.FRAME_RATE) {
        frameRate(gameSettings.getFrameRate());
    }
    if (activeSlider != SettingsSlider.NONE) gameSettings.save();
    activeSlider = SettingsSlider.NONE;
}

/** Применяет нелинейное затемнение: низкие значения яркости влияют сильнее. */
public void applyBrightness() {
    float brightness = constrain(gameSettings.getBrightness(), 0.0, 1.0);
    if (brightness >= 1.0) return;

    float darkness = pow(1 - brightness, 0.6);
    pushStyle();
    rectMode(CORNER);
    noStroke();
    fill(0, 0, 0, darkness * 255);
    rect(0, 0, width, height);
    popStyle();
}

public float gearX() { return width * 0.5; }
public float gearY() { return height * 0.70; }
public float gearR() { return height * 0.04; }

public void drawGearIconAtDefault() {
  drawGearIcon(gearX(), gearY(), gearR(), gearHover());
}

/** Отображает модальный диалог поверх экрана настроек. */
public void drawConfirmDialog() {

    noStroke();
    fill(0, 0, 0, 160);
    rect(width/2, height/2, width, height);

    float pw = width * 0.5;
    float ph = height * 0.32;
    fill(20, 26, 40, 245);
    rect(width/2, height/2, pw, ph, 16);
    stroke(0, 255, 200, 200);
    strokeWeight(2);
    noFill();
    rect(width/2, height/2, pw, ph, 16);
    noStroke();

    fill(230);
    textAlign(CENTER, CENTER);
    textSize(height * 0.035);
    String question = confirmAction == ConfirmAction.EXIT
        ? "Выйти из игры?"
        : "Выйти в главное меню?\nПрогресс забега будет потерян.";
    text(question, width/2, height/2 - height * 0.05);

    btnConfirmYes.display();
    btnConfirmNo.display();
}


/** Экран короткой анимации извлечения данных перед выбором сюжетного исхода. */
public void drawDataExtraction() {
    background(5, 9, 18);
    fill(0, 255, 210);
    textAlign(CENTER, CENTER);
    textSize(42);
    text("Извлечение данных...", logicalWidth() / 2, logicalHeight() / 2 - 45);

    float barWidth = 460;
    float barHeight = 14;
    float progress = constrain(1.0f - extractionTimer / 3.0f, 0.0f, 1.0f);
    noStroke();
    fill(35, 50, 65);
    rect(logicalWidth() / 2, logicalHeight() / 2 + 25, barWidth, barHeight, 7);
    fill(0, 220, 180);
    rect(logicalWidth() / 2 - barWidth / 2 + barWidth * progress / 2,
        logicalHeight() / 2 + 25, barWidth * progress, barHeight, 7);

    fill(150);
    textSize(16);
    text("Синхронизация архива", logicalWidth() / 2, logicalHeight() / 2 + 65);
}

/** Функциональная заглушка будущего экрана выбора концовки. */
public void drawEndingSelection() {
    background(7, 11, 20);
    fill(0, 255, 200);
    textAlign(CENTER, CENTER);
    textSize(48);
    text("АРХИВ ВОССТАНОВЛЕН", logicalWidth() / 2, 130);
    stroke(0, 255, 200, 120);
    strokeWeight(2);
    line(logicalWidth() * 0.25f, 170, logicalWidth() * 0.75f, 170);
    noStroke();

    fill(190);
    textAlign(CENTER, CENTER);
    textSize(22);
    text("Выбор концовки — временная заглушка", logicalWidth() / 2, 235);

    if (selectedEnding < 0) {
        drawEndingOption(0, "КОНЦОВКА A", 0.38);
        drawEndingOption(1, "КОНЦОВКА B", 0.52);
        fill(130);
        textSize(16);
        text("Нажмите на вариант, чтобы зафиксировать выбор", logicalWidth() / 2, 465);
    } else {
        fill(0, 255, 200);
        textSize(28);
        text("Выбрана: " + (selectedEnding == 0 ? "КОНЦОВКА A" : "КОНЦОВКА B"),
            logicalWidth() / 2, 350);
        fill(160);
        textSize(18);
        text("Сюжетный экран будет подключён отдельным обновлением.", logicalWidth() / 2, 395);
        drawEndingOption(2, "В ГЛАВНОЕ МЕНЮ", 0.70);
    }
}

/** Рисует вариант выбора концовки или кнопку выхода из заглушки. */
private void drawEndingOption(int option, String label, float yFraction) {
    float cx = logicalWidth() / 2;
    float cy = logicalHeight() * yFraction;
    float w = option == 2 ? 340 : 420;
    float h = 62;
    boolean hover = logicalMouseX() >= cx - w / 2 && logicalMouseX() <= cx + w / 2
        && logicalMouseY() >= cy - h / 2 && logicalMouseY() <= cy + h / 2;

    noStroke();
    fill(hover ? color(0, 180, 155) : color(28, 42, 58));
    rect(cx, cy, w, h, 10);
    stroke(0, 255, 200, 180);
    strokeWeight(2);
    noFill();
    rect(cx, cy, w, h, 10);
    noStroke();
    fill(235);
    textAlign(CENTER, CENTER);
    textSize(21);
    text(label, cx, cy);
}

/** Обрабатывает выбор заглушки и возврат в меню. */
public void handleEndingSelectionClick() {
    if (mouseButton != LEFT) return;

    float mx = logicalMouseX();
    float my = logicalMouseY();
    float cx = logicalWidth() / 2;

    if (selectedEnding < 0) {
        if (mx >= cx - 210 && mx <= cx + 210 && my >= 0.38f * logicalHeight() - 31
            && my <= 0.38f * logicalHeight() + 31) {
            selectedEnding = 0;
        } else if (mx >= cx - 210 && mx <= cx + 210 && my >= 0.52f * logicalHeight() - 31
            && my <= 0.52f * logicalHeight() + 31) {
            selectedEnding = 1;
        }
        return;
    }

    if (mx >= cx - 170 && mx <= cx + 170
        && my >= 0.70f * logicalHeight() - 31 && my <= 0.70f * logicalHeight() + 31) {
        screen = Screen.MENU;
    }
}
