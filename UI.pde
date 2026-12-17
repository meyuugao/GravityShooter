import processing.sound.*;

public Screen screen = Screen.MENU;
public Screen settingsReturnScreen = Screen.MENU;

public String confirmAction = "";

class Button {
    public final float rx, ry;
    public final float rw, rh;
    public final String label;
    public boolean hover = false;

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

public Button btnModes = new Button(0.5, 0.38, 0.25, 0.08, "Режимы");
public Button btnShop  = new Button(0.5, 0.48, 0.25, 0.08, "Магазин");
public Button btnExit  = new Button(0.5, 0.58, 0.25, 0.08, "Выход");

public Button btnEndless  = new Button(0.5, 0.38, 0.25, 0.08, "Бесконечный забег");
public Button btnTraining = new Button(0.5, 0.48, 0.25, 0.08, "Тренировка");

public Button btnBackToMenu  = new Button(0.90, 0.90, 0.13, 0.07, "← Назад");
public Button btnBackToModes = new Button(0.90, 0.90, 0.13, 0.07, "← Назад");

public Button btnBackToMainFromPause = new Button(0.50, 0.70, 0.25, 0.08, "В главное меню");
public Button btnExitFromPause       = new Button(0.50, 0.894, 0.25, 0.08, "Выход из игры");

public Button btnConfirmYes = new Button(0.42, 0.58, 0.13, 0.08, "Да");
public Button btnConfirmNo  = new Button(0.58, 0.58, 0.13, 0.08, "Нет");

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

    public float cx   = width/2;
    public float y    = height * 0.32;
    public float rowH = height * 0.09;

    drawSliderRow("Яркость", brightnessLevel, cx, y);
    y += rowH;

    drawSliderRow("Громкость", volumeLevel, cx, y);
    y += rowH * 1.2;

    fill(200);
    textSize(height * 0.028);
    text("Размер окна: " + presetNames[currentPreset], cx, y);
    y += rowH * 0.7;

    drawPresetButtons(cx, y);

    if (settingsReturnScreen != Screen.GAME) {
        btnBackToMenu.display();
    }

    if (settingsReturnScreen == Screen.GAME) {
        btnBackToMainFromPause.display();
        btnExitFromPause.display();
    }

    if (!confirmAction.equals("")) {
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
    public float halfW = width * 0.25;
    public float yLine = height * yFrac + height * 0.055;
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
    if (btnBackToModes.clicked()) { screen = Screen.MENU; }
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

    public int teeth = 8;
    public float outerR = r;
    public float innerR = r * 0.75;
    public float toothWidthOuter = r * 0.3;
    public float toothWidthInner = r * 0.45;

    public color mainColor = hover ? color(0, 255, 200) : color(200);
    public color darkColor = color(15, 20, 30);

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

public float brightnessLevel = 1.0;
public float volumeLevel = 0.7;
public String activeSlider = "";

public final int[][] windowPresets = {
    {1280, 720},
    {1920, 1080},
    {1366, 768},
    {1600, 900},
    {2560, 1440}
};

public final String[] presetNames = {"1280×720", "1920×1080", "1366×768", "1600×900", "2560×1440"};
public int currentPreset = 0;

public float sliderW() { return width * 0.4; }
public float sliderH() { return height * 0.018; }

public void drawSliderRow(String label, float value, float cx, float y) {

    fill(200);
    textAlign(CENTER, CENTER);
    textSize(height * 0.028);
    text(label, cx, y - height * 0.035);

    public float sw = sliderW();
    public float sh = sliderH();
    noStroke();
    fill(40, 50, 70);
    rect(cx, y, sw, sh, sh/2);

    fill(0, 200, 170);
    rect(cx - sw/2 + sw * value / 2, y, sw * value, sh, sh/2);

    public float knobX = cx - sw/2 + sw * value;
    fill(0, 255, 200);
    circle(knobX, y, sh * 2.2);

    fill(150);
    textSize(height * 0.022);
    text(int(value * 100) + "%", cx + sw/2 + width * 0.05, y);
}

public boolean sliderClicked(float cx, float y) {
    public float sw = sliderW();
    public float sh = sliderH();

    return mouseX > cx - sw/2 && mouseX < cx + sw/2
        && mouseY > y - sh && mouseY < y + sh;
}

public float sliderValueAt(float cx) {
    public float sw = sliderW();
    return constrain((mouseX - (cx - sw/2)) / sw, 0, 1);
}

public void drawPresetButtons(float cx, float y) {
    public int n = windowPresets.length;
    public float bw = width * 0.16;
    public float bh = height * 0.06;
    public float gap = width * 0.01;
    public float totalW = n * bw + (n - 1) * gap;
    public float startX = cx - totalW/2 + bw/2;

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

public void handleSettingsClick() {

    if (!confirmAction.equals("")) {
        if (btnConfirmYes.clicked()) {
            if (confirmAction.equals("exit")) {
                exit();
            } else if (confirmAction.equals("menu")) {
                paused = false;
                resetGame();
                screen = Screen.MENU;
            }
            confirmAction = "";
            return;
        }
        if (btnConfirmNo.clicked()) {
            confirmAction = "";
            return;
        }
        return;
    }

    public float cx = width/2;
    public float y  = height * 0.32;
    public float rowH = height * 0.09;

    if (sliderClicked(cx, y)) {
        activeSlider = "bright";
        brightnessLevel = sliderValueAt(cx);
    }
    y += rowH;

    if (sliderClicked(cx, y)) {
        activeSlider = "volume";
        volumeLevel = sliderValueAt(cx);
    }
    y += rowH * 1.2;

    y += rowH * 0.7;
    public int n = windowPresets.length;
    public float bw = width * 0.16;
    public float bh = height * 0.06;
    public float gap = width * 0.01;
    public float totalW = n * bw + (n - 1) * gap;
    public float startX = cx - totalW/2 + bw/2;
    for (int i = 0; i < n; i++) {
        float bx = startX + i * (bw + gap);
        if (mouseX > bx - bw/2 && mouseX < bx + bw/2
            && mouseY > y - bh/2 && mouseY < y + bh/2) {
            currentPreset = i;
            surface.setSize(windowPresets[i][0], windowPresets[i][1]);
        }
    }

    if (settingsReturnScreen != Screen.GAME && btnBackToMenu.clicked()) {
        screen = Screen.MENU;
    }

    if (settingsReturnScreen == Screen.GAME) {
        if (btnBackToMainFromPause.clicked()) {
            confirmAction = "menu";
        }
        if (btnExitFromPause.clicked()) {
            confirmAction = "exit";
        }
    }
}

public void mouseDragged() {
    if (screen != Screen.SETTINGS) return;
    if (!confirmAction.equals("")) return;

    public float cx = width/2;

    if (activeSlider.equals("bright")) {
        brightnessLevel = sliderValueAt(cx);
    } else if (activeSlider.equals("volume")) {
        volumeLevel = sliderValueAt(cx);
    }
}

public void mouseReleased() {
    activeSlider = "";
}

/** Применяет нелинейное затемнение: низкие значения яркости влияют сильнее. */
public void applyBrightness() {
    public float b = constrain(brightnessLevel, 0.25, 1.0);
    if (b < 1.0) {
        float darkness = pow(1 - b, 0.6);
        noStroke();
        fill(0, 0, 0, darkness * 255);
        rect(width/2, height/2, width, height);
    }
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

    public float pw = width * 0.5;
    public float ph = height * 0.32;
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
    public String question = confirmAction.equals("exit")
        ? "Выйти из игры?"
        : "Выйти в главное меню?\nПрогресс забега будет потерян.";
    text(question, width/2, height/2 - height * 0.05);

    btnConfirmYes.display();
    btnConfirmNo.display();
}
