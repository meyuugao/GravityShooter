// Константы интерфейса
public final HashMap<String, int[][]> windowPresets = new HashMap<String, int[][]>() {{
    put("1280×720", new int[][] {{1280, 720}});
    put("1920×1080", new int[][] {{1920, 1080}});
    put("1366×768", new int[][] {{1366, 768}});
    put("1600×900", new int[][] {{1600, 900}});
    put("2560×1440", new int[][] {{2560, 1440}});
}}; // Имя каждого пресета хранится вместе с его разрешением.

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

    /** Возвращает горизонтальный центр кнопки в координатах окна. */
    public float x() { return rx * width; }
    /** Возвращает вертикальный центр кнопки в координатах окна. */
    public float y() { return ry * height; }
    /** Возвращает ширину кнопки в координатах окна. */
    public float w() { return rw * width; }
    /** Возвращает высоту кнопки в координатах окна. */
    public float h() { return rh * height; }

    /** Проверяет, находится ли указатель внутри прямоугольника кнопки. */
    public boolean isHover() {
        return mouseX > x() - w()/2 && mouseX < x() + w()/2
            && mouseY > y() - h()/2 && mouseY < y() + h()/2;
    }

    /** Отрисовывает кнопку и обновляет состояние наведения указателя. */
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

    /** Проверяет, находится ли указатель внутри кнопки. */
    public boolean clicked() { return isHover(); }
}

// Неизменяемые кнопки экранов
public final Button btnNewGame = new Button(0.5, 0.35, 0.25, 0.07, "Начать новую игру");
public final Button btnModes = new Button(0.5, 0.44, 0.25, 0.07, "Режимы");
public final Button btnShop = new Button(0.5, 0.53, 0.25, 0.07, "Магазин");
public final Button btnExit = new Button(0.5, 0.75, 0.25, 0.07, "Выход");
public final Button btnStory = new Button(0.5, 0.38, 0.25, 0.08, "Сюжет");
public final Button btnEndless = new Button(0.5, 0.48, 0.25, 0.08, "Бесконечный забег");
public final Button btnAchievements = new Button(0.5, 0.62, 0.25, 0.07, "Достижения"); // Открыть список достижений.
public final Button btnBackToMenu = new Button(0.90, 0.90, 0.13, 0.07, "← Назад"); // Возврат в главное меню.
public final Button btnBackToModes = new Button(0.90, 0.90, 0.13, 0.07, "← Назад"); // Возврат к выбору режима.
public final Button btnBackToMainFromPause = new Button(0.50, 0.80, 0.25, 0.08, "В главное меню"); // Выход из паузы в главное меню.
public final Button btnExitFromPause = new Button(0.50, 0.894, 0.25, 0.08, "Выход из игры"); // Выход из приложения из меню паузы.
public final Button btnConfirmYes = new Button(0.42, 0.58, 0.13, 0.08, "Да"); // Подтверждение модального действия.
public final Button btnConfirmNo = new Button(0.58, 0.58, 0.13, 0.08, "Нет"); // Отмена модального действия.

/** Отрисовывает главное меню и активное модальное подтверждение. */
public void drawMenu() {
    background(12, 14, 22);
    drawTitle("GRAVITY SHOOTER", 0.20);
    if (confirmAction == ConfirmAction.NONE) {
        btnNewGame.display();
        btnModes.display();
        btnShop.display();
        btnAchievements.display();
        btnExit.display();
        drawGearIconAtDefault();
    } else {
        drawConfirmDialog();
    }
}

/** Отрисовывает экран выбора игрового режима. */
public void drawModesScreen() {
    background(12, 14, 22);
    drawTitle("ВЫБОР РЕЖИМА", 0.20);
    btnStory.display();
    btnEndless.display();
    drawLockedEndlessHint();
    btnBackToMenu.display();
}

/** Отрисовывает описание сюжетного режима. */
public void drawStoryScreen() {
    background(12, 14, 22);
    drawTitle("СЮЖЕТ", 0.20);
    fill(180); textSize(height * 0.025);
    text("Пройдите сюжет и выберите концовку, чтобы открыть бесконечный забег.",
        width/2, height*0.34, width*0.76, height*0.12);
    btnBackToModes.display();
}

/** Отрисовывает магазин доступных скинов. */
public void drawShopScreen() {
    background(12, 14, 22);
    drawTitle("МАГАЗИН", 0.20);
    fill(180);
    textSize(height * 0.028);
    text("Очки: " + progression.getCoins(), width/2, height*0.30);
    drawShopItems();
    btnBackToMenu.display();
}

/** Отрисовывает настройки приложения и элементы управления ими. */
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
    text("Размер окна: " + gameSettings.getWindowPreset(), cx, y);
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

/** Отрисовывает заголовок экрана и декоративную линию. */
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

/** Обрабатывает нажатия элементов главного меню. */
public void handleMenuClick() {
    if (confirmAction != ConfirmAction.NONE) {
        if (btnConfirmYes.clicked()) {
            ConfirmAction action = confirmAction;
            confirmAction = ConfirmAction.NONE;
            if (action == ConfirmAction.NEW_GAME) {
                progression.resetAll();
                resetGame();
                // resetGame() уже сбрасывает состояние вступления.
                screen = Screen.MENU;
            } else if (action == ConfirmAction.EXIT) {
                progression.save();
                gameSettings.save();
                exit();
            }
        } else if (btnConfirmNo.clicked()) {
            confirmAction = ConfirmAction.NONE;
        }
        return;
    }
    if (btnNewGame.clicked()) {
        confirmAction = ConfirmAction.NEW_GAME;
        return;
    }
    if (btnModes.clicked()) {
        screen = Screen.MODES;
        return;
    }
    if (btnShop.clicked()) {
        screen = Screen.SHOP;
        return;
    }
    if (btnAchievements.clicked()) {
        screen = Screen.ACHIEVEMENTS;
        return;
    }
    if (btnExit.clicked()) {
        confirmAction = ConfirmAction.EXIT;
        return;
    }
    if (gearHover()) {
        settingsReturnScreen = Screen.MENU;
        screen = Screen.SETTINGS;
    }
}

/** Обрабатывает выбор режима и возврат из меню режимов. */
public void handleModesClick() {
    if (btnStory.clicked()) { startStory(); }
    if (btnEndless.clicked() && progression.isEndlessUnlocked()) { startEndless(); }
    if (btnBackToMenu.clicked()) { screen = Screen.MENU; }
}

/** Обрабатывает нажатия на экране описания сюжета. */
public void handleStoryClick() {
    if (btnBackToModes.clicked()) { screen = Screen.MODES; }
}

/** Обрабатывает покупку или выбор скина в магазине. */
public void handleShopClick() {
    if (btnBackToMenu.clicked()) {
        screen = Screen.MENU;
        return;
    }

    for (int i = 0; i < 4; i++) {
        float x = width * (0.20f + i * 0.20f);
        float y = height * 0.53f;
        boolean clicked = dist(mouseX, mouseY, x, y) < 48
            || (mouseX > x - 75 && mouseX < x + 75
                && mouseY > y + 25 && mouseY < y + 90);

        if (!clicked) continue;

        if (progression.buyOrSelectSkin(i)) {
            applySelectedSkinToPlayer();
        }
        return;
    }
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

/** Проверяет наведение указателя на значок настроек. */
public boolean gearHover() {
    return dist(mouseX, mouseY, gearX(), gearY()) < gearR() + 10;
}

/** Возвращает ширину ползунка относительно текущего окна. */
public float sliderW() { return width * 0.4; }
/** Возвращает высоту ползунка относительно текущего окна. */
public float sliderH() { return height * 0.018; }

/** Отрисовывает строку настройки с подписью, шкалой и текущим значением. */
public void drawSliderRow(String label, float value, float cx, float y) {
    drawSliderRow(label, value, cx, y, int(value * 100) + "%");
}

/** Отрисовывает строку настройки с подписью, шкалой и текущим значением. */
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

/** Проверяет, нажал ли пользователь на область ползунка. */
public boolean sliderClicked(float cx, float y) {
    float sw = sliderW();
    float sh = sliderH();

    return mouseX > cx - sw/2 && mouseX < cx + sw/2
        && mouseY > y - sh && mouseY < y + sh;
}

/** Преобразует координату указателя в нормализованное значение ползунка. */
public float sliderValueAt(float cx) {
    float sw = sliderW();
    return constrain((mouseX - (cx - sw/2)) / sw, 0, 1);
}

/** Отрисовывает доступные пресеты размера окна. */
public void drawPresetButtons(float cx, float y) {
    int n = windowPresets.size();
    float bw = width * 0.16;
    float bh = height * 0.06;
    float gap = width * 0.01;
    float totalW = n * bw + (n - 1) * gap;
    float startX = cx - totalW/2 + bw/2;
    int i = 0;

    for (String presetName : windowPresets.keySet()) {
        float bx = startX + i * (bw + gap);
        boolean hov = mouseX > bx - bw/2 && mouseX < bx + bw/2
            && mouseY > y - bh/2 && mouseY < y + bh/2;

        noStroke();
        fill(presetName.equals(gameSettings.getWindowPreset()) ? color(0, 200, 170) : (hov ? color(60, 80, 110) : color(30, 40, 60)));
        rect(bx, y, bw, bh, 8);
        stroke(0, 255, 200, 160);
        strokeWeight(2);
        noFill();
        rect(bx, y, bw, bh, 8);
        noStroke();
        fill(220);
        textSize(height * 0.02);
        text(presetName, bx, y);
        i++;
    }
}

/** Обрабатывает взаимодействие с элементами экрана настроек. */
public void handleSettingsClick() {
    if (confirmAction != ConfirmAction.NONE) {
        if (btnConfirmYes.clicked()) {
            if (confirmAction == ConfirmAction.EXIT) {
                progression.save();
                gameSettings.save();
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
    int n = windowPresets.size();
    float bw = width * 0.16;
    float bh = height * 0.06;
    float gap = width * 0.01;
    float totalW = n * bw + (n - 1) * gap;
    float startX = cx - totalW/2 + bw/2;
    int i = 0;
    for (String presetName : windowPresets.keySet()) {
        float bx = startX + i * (bw + gap);
        if (mouseX > bx - bw/2 && mouseX < bx + bw/2
            && mouseY > y - bh/2 && mouseY < y + bh/2) {
            gameSettings.setWindowPreset(presetName);
            int[] dimensions = windowPresets.get(presetName)[0];
            surface.setSize(dimensions[0], dimensions[1]);
            gameSettings.save();
        }
        i++;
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

/** Обновляет значение активного ползунка при перетаскивании. */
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

/** Завершает изменение ползунка и сохраняет настройки. */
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

/** Возвращает горизонтальную координату значка настроек. */
public float gearX() { return width * 0.92; }
/** Возвращает вертикальную координату значка настроек. */
public float gearY() { return height * 0.88; }
/** Возвращает радиус значка настроек. */
public float gearR() { return height * 0.04; }

/** Отрисовывает значок настроек в стандартной позиции окна. */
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
    String question;
    if (confirmAction == ConfirmAction.EXIT) {
        question = "Вы действительно хотите выйти из игры?\nВесь прогресс будет сохранён.";
    } else if (confirmAction == ConfirmAction.NEW_GAME) {
        question = "Вы действительно хотите начать сначала?\nВесь полученный прогресс будет утерян.";
    } else {
        question = "Выйти в главное меню?\nПрогресс текущего забега будет потерян.";
    }
    textSize(height * 0.026);
    text(question, width/2, height/2 - height * 0.05, width * 0.42, height * 0.13);

    btnConfirmYes.display();
    btnConfirmNo.display();
}


/** Отрисовывает список достижений и их текущие состояния. */
public void drawAchievementsScreen() {
    background(12,14,22); drawTitle("ДОСТИЖЕНИЯ",0.18);
    String[] names={"Остаться на станции","Уйти со станции","Достигнуть 250 м"};
    String[] desc={"Выбрать концовку «Остаться»","Выбрать концовку «Уйти»","Преодолеть 250 метров"};
    for(int i=0;i<3;i++){
        float y=height*(0.34+i*0.13);
        fill(progression.hasAchievement(i)?color(0,210,160):color(90,100,115));
        rect(width/2,y,width*0.58,height*0.09,10);
        fill(255); textSize(height*0.025);
        text((progression.hasAchievement(i)?"Получено: ":"Не получено: ")+names[i]+" — "+desc[i],width/2,y);
    }
    btnBackToMenu.display();
}
/** Отрисовывает доступные скины, стоимость и состояние покупки. */
public void drawShopItems() {
    String[] names = {"Стандартный", "Бирюзовый", "Фиолетовый", "Золотой"};
    int[] prices = {0, 100, 250, 500};

    for (int i = 0; i < names.length; i++) {
        float x = width * (0.20f + i * 0.20f);
        float y = height * 0.53f;

        fill(progression.getSkinColor(i));
        circle(x, y, 42);

        fill(220);
        textSize(height * 0.022f);
        String status = progression.isSkinOwned(i)
            ? (progression.getSelectedSkin() == i ? "Выбран" : "Выбрать")
            : "Купить: " + prices[i];

        text(names[i], x, y + height * 0.062f);
        text(status, x, y + height * 0.094f);
    }
}
/** Показывает условие открытия бесконечного режима. */
public void drawLockedEndlessHint() {
    if (progression.isEndlessUnlocked()) return;

    fill(255, 170, 100);
    textSize(height * 0.022f);
    text("Откроется после прохождения сюжета", width / 2, height * 0.59f);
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
    float progress = constrain(1.0f - gameController.getExtractionTimer() / 3.0f, 0.0f, 1.0f);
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

/** Экран выбора сюжетного исхода после извлечения данных. */
public void drawEndingSelection() {
    background(7, 11, 20);
    fill(0, 255, 200);
    textAlign(CENTER, CENTER);
    textSize(46);
    text("АРХИВ ВОССТАНОВЛЕН", logicalWidth() / 2, 125);

    fill(190);
    textSize(22);
    text("Как поступит бегун?", logicalWidth() / 2, 205);

    drawStoryActionButton(logicalWidth() / 2, 310, 620, 72, "ОСТАТЬСЯ НА СТАНЦИИ");
    drawStoryActionButton(logicalWidth() / 2, 420, 620, 72, "ПОКИНУТЬ СТАНЦИЮ");

    fill(130);
    textSize(16);
    text("Выбранный исход повлияет на концовку истории.", logicalWidth() / 2, 520);
}

/** Предлагает посмотреть концовку или сразу перейти к бесконечному режиму. */
public void drawPostStoryChoice() {
    background(7, 11, 20);
    fill(0, 255, 200);
    textAlign(CENTER, CENTER);
    textSize(48);
    text("ИСТОРИЯ ЗАВЕРШЕНА", logicalWidth() / 2, 135);

    fill(210);
    textSize(23);
    text("Что будете делать дальше?", logicalWidth() / 2, 220);

    drawStoryActionButton(logicalWidth() / 2, 335, 620, 76, "ПОСМОТРЕТЬ КОНЦОВОЧКУ");
    drawStoryActionButton(logicalWidth() / 2, 450, 620, 76, "ПРОДОЛЖИТЬ В БЕСКОНЕЧНОМ РЕЖИМЕ");
}

/** Показывает выбранный сюжетный исход; после просмотра доступен бесконечный режим. */
public void drawStoryEndingView() {
    background(5, 9, 18);
    fill(0, 255, 200);
    textAlign(CENTER, CENTER);
    textSize(46);
    text("КОНЕЦ ИСТОРИИ", logicalWidth() / 2, 145);

    fill(255, 220, 150);
    textSize(25);
    String endingTitle = gameController.getSelectedEnding() == 0
        ? "ОСТАТЬСЯ НА СТАНЦИИ"
        : "ПОКИНУТЬ СТАНЦИЮ";
    text(endingTitle, logicalWidth() / 2, 230);

    fill(215);
    textSize(23);
    textLeading(34);
    String endingText = gameController.getSelectedEnding() == 0
        ? "Бегун принимает условия корпорации. Станция продолжает работать, а долг превращает каждый новый забег в ещё одну смену."
        : "Бегун отказывается от условий корпорации и покидает станцию. Впереди неизвестность — но теперь решение принадлежит ему.";
    text(endingText, logicalWidth() / 2, 300, 880, 140);

    drawStoryActionButton(logicalWidth() / 2, 520, 620, 76, "ПРОДОЛЖИТЬ В БЕСКОНЕЧНОМ РЕЖИМЕ");
}

/** Рисует кнопку сюжетного экрана в логических координатах. */
private void drawStoryActionButton(float cx, float cy, float w, float h, String label) {
    float mx = logicalMouseX();
    float my = logicalMouseY();
    boolean hover = mx >= cx - w / 2 && mx <= cx + w / 2
        && my >= cy - h / 2 && my <= cy + h / 2;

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

private boolean isInsideStoryButton(float mx, float my, float cx, float cy, float w, float h) {
    return mx >= cx - w / 2 && mx <= cx + w / 2
        && my >= cy - h / 2 && my <= cy + h / 2;
}

/** Обрабатывает выбор сюжетного исхода. */
public void handleEndingSelectionClick() {
    if (mouseButton != LEFT) return;

    float mx = logicalMouseX();
    float my = logicalMouseY();
    float cx = logicalWidth() / 2;

    if (isInsideStoryButton(mx, my, cx, 310, 620, 72)) finishStory(0);
    else if (isInsideStoryButton(mx, my, cx, 420, 620, 72)) finishStory(1);
}

/** Обрабатывает выбор между просмотром концовки и бесконечным режимом. */
public void handlePostStoryChoiceClick() {
    if (mouseButton != LEFT) return;

    float mx = logicalMouseX();
    float my = logicalMouseY();
    float cx = logicalWidth() / 2;

    if (isInsideStoryButton(mx, my, cx, 335, 620, 76)) {
        gameController.showEndingView();
    } else if (isInsideStoryButton(mx, my, cx, 450, 620, 76)) {
        startEndless();
    }
}

/** После просмотра концовки запускает бесконечный режим. */
public void handleStoryEndingViewClick() {
    if (mouseButton != LEFT) return;

    float mx = logicalMouseX();
    float my = logicalMouseY();
    if (isInsideStoryButton(mx, my, logicalWidth() / 2, 520, 620, 76)) {
        startEndless();
    }
}
