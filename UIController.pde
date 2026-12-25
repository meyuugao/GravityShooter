/** Управляет взаимодействиями с меню, настройками и сюжетными UI-экранами. */
class UIController {
    private final GravityShooter app;
    private Screen settingsReturnScreen = Screen.MENU;
    private ConfirmAction confirmAction = ConfirmAction.NONE;
    private SettingsSlider activeSlider = SettingsSlider.NONE;

    UIController(GravityShooter app) { this.app = app; }

    public Screen getSettingsReturnScreen() { return settingsReturnScreen; }
    public ConfirmAction getConfirmAction() { return confirmAction; }

    /** Обрабатывает Escape и навигацию между экранами. */
    public boolean handleEscape() {
        if (confirmAction != ConfirmAction.NONE) {
            confirmAction = ConfirmAction.NONE;
            return true;
        }
        if (app.applicationState.isScreen(Screen.GAME) && isStoryTransitionLocked()) return true;
        if (app.applicationState.isScreen(Screen.GAME)) {
            settingsReturnScreen = Screen.GAME;
            app.gameController.getInputController().reset();
            app.gameController.getPlayer().stopFootsteps();
            app.applicationState.showScreen(Screen.SETTINGS);
        } else if (app.applicationState.isScreen(Screen.SETTINGS) && settingsReturnScreen == Screen.GAME) {
            app.applicationState.showScreen(Screen.GAME);
        } else if (app.applicationState.isScreen(Screen.SETTINGS) || app.applicationState.isScreen(Screen.MODES)
            || app.applicationState.isScreen(Screen.SHOP) || app.applicationState.isScreen(Screen.ACHIEVEMENTS)
            || app.applicationState.isScreen(Screen.STORY)) {
            app.applicationState.showScreen(Screen.MENU);
            confirmAction = ConfirmAction.NONE;
        }
        return true;
    }

    /** Возвращает true, если нажатие мыши обработано интерфейсом. */
    public boolean handleMousePressed() {
        if (app.applicationState.isScreen(Screen.MENU)) { handleMenuClick(); return true; }
        if (app.applicationState.isScreen(Screen.SETTINGS)) { handleSettingsClick(); return true; }
        if (app.applicationState.isScreen(Screen.MODES)) { handleModesClick(); return true; }
        if (app.applicationState.isScreen(Screen.STORY)) { handleStoryClick(); return true; }
        if (app.applicationState.isScreen(Screen.SHOP)) { handleShopClick(); return true; }
        if (app.applicationState.isScreen(Screen.ACHIEVEMENTS)) {
            if (app.btnBackToMenu.clicked()) app.applicationState.showScreen(Screen.MENU);
            return true;
        }

        GamePhase phase = app.gameController.getGamePhase();
        if (app.gameController.isStartPromptActive()
            || phase == GamePhase.EXTRACTING || phase == GamePhase.DATA_EXTRACTION) return true;
        if (phase == GamePhase.ENDING_SELECTION) { handleEndingSelectionClick(); return true; }
        if (phase == GamePhase.POST_STORY_CHOICE) { handlePostStoryChoiceClick(); return true; }
        if (phase == GamePhase.ENDING_VIEW) { handleStoryEndingViewClick(); return true; }
        if (phase == GamePhase.GAME_OVER) {
            if (app.isStoryMode()) {
                if (app.mouseButton == PConstants.LEFT) app.startStory();
                if (app.mouseButton == PConstants.RIGHT) app.applicationState.showScreen(Screen.MENU);
            } else {
                if (app.mouseButton == PConstants.LEFT) { app.resetGame(); app.startEndless(); }
                if (app.mouseButton == PConstants.RIGHT) app.applicationState.showScreen(Screen.MENU);
            }
            return true;
        }
        if (app.isStoryMode() && app.gameController.isIntroActive()) {
            app.gameController.advanceIntro(app.mouseButton);
            return true;
        }
        return false;
    }

    public void mouseDragged() {
        if (!app.applicationState.isScreen(Screen.SETTINGS) || confirmAction != ConfirmAction.NONE) return;
        float cx = app.width / 2.0f;
        if (activeSlider == SettingsSlider.BRIGHTNESS) {
            app.gameSettings.setBrightnessSliderValue(sliderValueAt(cx));
        } else if (activeSlider == SettingsSlider.VOLUME) {
            app.gameSettings.setVolume(sliderValueAt(cx));
            app.audio.applyVolume();
        } else if (activeSlider == SettingsSlider.FRAME_RATE) {
            app.gameSettings.setFrameRate(30 + PApplet.round(sliderValueAt(cx) * 210));
        }
    }

    public void mouseReleased() {
        if (activeSlider == SettingsSlider.FRAME_RATE) app.frameRate(app.gameSettings.getFrameRate());
        if (activeSlider != SettingsSlider.NONE) app.gameSettings.save();
        activeSlider = SettingsSlider.NONE;
    }

    private void handleMenuClick() {
        if (confirmAction != ConfirmAction.NONE) {
            if (app.btnConfirmYes.clicked()) {
                ConfirmAction action = confirmAction;
                confirmAction = ConfirmAction.NONE;
                if (action == ConfirmAction.NEW_GAME) {
                    app.progression.resetAll();
                    app.resetGame();
                    app.applicationState.showScreen(Screen.MENU);
                } else if (action == ConfirmAction.EXIT) {
                    app.progression.save();
                    app.gameSettings.save();
                    app.exit();
                }
            } else if (app.btnConfirmNo.clicked()) confirmAction = ConfirmAction.NONE;
            return;
        }
        if (app.btnNewGame.clicked()) { confirmAction = ConfirmAction.NEW_GAME; return; }
        if (app.btnModes.clicked()) { app.applicationState.showScreen(Screen.MODES); return; }
        if (app.btnShop.clicked()) { app.applicationState.showScreen(Screen.SHOP); return; }
        if (app.btnAchievements.clicked()) { app.applicationState.showScreen(Screen.ACHIEVEMENTS); return; }
        if (app.btnExit.clicked()) { confirmAction = ConfirmAction.EXIT; return; }
        if (gearHover()) { settingsReturnScreen = Screen.MENU; app.applicationState.showScreen(Screen.SETTINGS); }
    }

    private void handleModesClick() {
        if (app.btnStory.clicked()) app.startStory();
        if (app.btnEndless.clicked() && app.progression.isEndlessUnlocked()) app.startEndless();
        if (app.btnBackToMenu.clicked()) app.applicationState.showScreen(Screen.MENU);
    }

    private void handleStoryClick() {
        if (app.btnBackToModes.clicked()) app.applicationState.showScreen(Screen.MODES);
    }

    private void handleShopClick() {
        if (app.btnBackToMenu.clicked()) { app.applicationState.showScreen(Screen.MENU); return; }
        for (int i = 0; i < 2; i++) {
            float x = app.width * (i == 0 ? 0.35f : 0.65f);
            float y = app.height * 0.53f;
            boolean clicked = PApplet.dist(app.mouseX, app.mouseY, x, y) < 48
                || (app.mouseX > x - 75 && app.mouseX < x + 75
                    && app.mouseY > y + 25 && app.mouseY < y + 100);
            if (!clicked) continue;
            if (app.progression.buyOrSelectSkin(i)) app.applySelectedSkinToPlayer();
            return;
        }
    }

    public boolean gearHover() {
        return PApplet.dist(app.mouseX, app.mouseY, app.gearX(), app.gearY()) < app.gearR() + 10;
    }

    private boolean sliderClicked(float cx, float y) {
        float sw = app.sliderW(), sh = app.sliderH();
        return app.mouseX > cx - sw/2 && app.mouseX < cx + sw/2
            && app.mouseY > y - sh && app.mouseY < y + sh;
    }

    private float sliderValueAt(float cx) {
        float sw = app.sliderW();
        return PApplet.constrain((app.mouseX - (cx - sw/2)) / sw, 0, 1);
    }

    private void handleSettingsClick() {
        if (confirmAction != ConfirmAction.NONE) {
            if (app.btnConfirmYes.clicked()) {
                if (confirmAction == ConfirmAction.EXIT) {
                    app.progression.save(); app.gameSettings.save(); app.exit();
                } else if (confirmAction == ConfirmAction.MENU) {
                    app.resetGame(); app.applicationState.showScreen(Screen.MENU);
                }
                confirmAction = ConfirmAction.NONE;
                return;
            }
            if (app.btnConfirmNo.clicked()) { confirmAction = ConfirmAction.NONE; return; }
            return;
        }

        float cx = app.width/2.0f, y = app.height*0.32f, rowH = app.height*0.09f;
        if (sliderClicked(cx,y)) { activeSlider=SettingsSlider.BRIGHTNESS; app.gameSettings.setBrightnessSliderValue(sliderValueAt(cx)); }
        y += rowH;
        if (sliderClicked(cx,y)) { activeSlider=SettingsSlider.VOLUME; app.gameSettings.setVolume(sliderValueAt(cx)); app.audio.applyVolume(); }
        y += rowH;
        if (sliderClicked(cx,y)) { activeSlider=SettingsSlider.FRAME_RATE; app.gameSettings.setFrameRate(30+PApplet.round(sliderValueAt(cx)*210)); }
        y += rowH*1.2f; y += rowH*0.7f;

        int n=app.windowPresets.size();
        float bw=app.width*0.16f, bh=app.height*0.06f, gap=app.width*0.01f;
        float totalW=n*bw+(n-1)*gap, startX=cx-totalW/2+bw/2;
        int i=0;
        for(String presetName:app.windowPresets.keySet()) {
            float bx=startX+i*(bw+gap);
            if(app.mouseX>bx-bw/2 && app.mouseX<bx+bw/2
                && app.mouseY>y-bh/2 && app.mouseY<y+bh/2) {
                app.gameSettings.setWindowPreset(presetName);
                int[] dimensions=app.windowPresets.get(presetName)[0];
                app.surface.setSize(dimensions[0],dimensions[1]);
                app.gameSettings.save();
            }
            i++;
        }
        if(settingsReturnScreen!=Screen.GAME && app.btnBackToMenu.clicked()) app.applicationState.showScreen(Screen.MENU);
        if(settingsReturnScreen==Screen.GAME) {
            if(app.btnBackToMainFromPause.clicked()) confirmAction=ConfirmAction.MENU;
            if(app.btnExitFromPause.clicked()) confirmAction=ConfirmAction.EXIT;
        }
    }

    private boolean isInsideStoryButton(float mx,float my,float cx,float cy,float w,float h) {
        return mx>=cx-w/2 && mx<=cx+w/2 && my>=cy-h/2 && my<=cy+h/2;
    }

    private void handleEndingSelectionClick() {
        if(app.mouseButton!=PConstants.LEFT)return;
        float mx=app.logicalMouseX(), my=app.logicalMouseY(), cx=app.logicalWidth()/2;
        if(isInsideStoryButton(mx,my,cx,310,620,72)) app.finishStory(0);
        else if(isInsideStoryButton(mx,my,cx,420,620,72)) app.finishStory(1);
    }

    private void handlePostStoryChoiceClick() {
        if(app.mouseButton!=PConstants.LEFT)return;
        float mx=app.logicalMouseX(), my=app.logicalMouseY(), cx=app.logicalWidth()/2;
        if(isInsideStoryButton(mx,my,cx,335,620,76)) app.gameController.showEndingView();
        else if(isInsideStoryButton(mx,my,cx,450,620,76)) app.startEndless();
    }

    private void handleStoryEndingViewClick() {
        if(app.mouseButton!=PConstants.LEFT)return;
        float mx=app.logicalMouseX(), my=app.logicalMouseY();
        if(isInsideStoryButton(mx,my,app.logicalWidth()/2,520,620,76)) app.startEndless();
    }

    private boolean isStoryTransitionLocked() {
        GamePhase phase=app.gameController.getGamePhase();
        return phase==GamePhase.EXTRACTING || phase==GamePhase.DATA_EXTRACTION
            || phase==GamePhase.ENDING_SELECTION || phase==GamePhase.POST_STORY_CHOICE
            || phase==GamePhase.ENDING_VIEW;
    }
}
