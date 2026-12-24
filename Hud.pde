/** Отображение игровых показателей и состояния забега. */
class Hud {
    // Внешние зависимости
    private final PApplet app; // Контекст Processing для отрисовки интерфейса.
    private final RunState runState; // Источник показателей текущего забега.
    private final Player player; // Источник количества оставшихся жизней.
    private final PImage healthSprite; // Изображение иконки здоровья.

    public Hud(PApplet app, RunState runState, Player player, PImage healthSprite) {
        this.app = app;
        this.runState = runState;
        this.player = player;
        this.healthSprite = healthSprite;
    }


    /** Подсказки управления для безопасного экрана перед стартом забега. */
    public void drawStartControls() {
        app.pushStyle();
        app.fill(230);
        app.textAlign(PConstants.LEFT, PConstants.CENTER);
        app.textSize(19);
        app.text("A/D или ←/→ — движение", 28, 40);
        app.text("ПРОБЕЛ / ↑ — прыжок", 28, 70);
        app.text("S / ↓ — присесть", 290, 40);
        app.text("ПКМ — сменить гравитацию", 290, 70);
        app.textAlign(PConstants.CENTER, PConstants.CENTER);
        app.textSize(34);
        app.fill(0, 255, 190);
        app.text("НАЖМИТЕ ЛЮБУЮ КЛАВИШУ, ЧТОБЫ НАЧАТЬ", 640, 345);
        app.fill(160);
        app.textSize(16);
        app.text("Esc — настройки", 640, 390);
        app.popStyle();
    }

    /** Отрисовывает подсказки управления, показатели забега и активные усиления. */
    /** Отрисовывает показатели забега, здоровье и активные временные усиления. */
    public void draw() {
        app.pushStyle();
        app.textAlign(PConstants.LEFT, PConstants.CENTER);
        app.fill(255);
        app.textSize(18);
        app.noStroke();

        app.text("A/D или ←/→ — движение", 28, 40);
        app.text("ПРОБЕЛ / ↑ — прыжок", 28, 70);
        app.text("S / ↓ — присесть", 290, 40);
        app.text("ПКМ — сменить гравитацию", 290, 70);

        app.textSize(18);
        // Левое выравнивание фиксирует начало строк: рост числа разрядов
        // больше не сдвигает подписи относительно HUD.
        app.text("Дистанция: " + nf(runState.getDistance(), 1, 1) + " м", 28, 130);
        app.text("Уничтожено: " + runState.getKillCount(), 28, 155);
        app.text("Очки: " + round(runState.getScore()), 28, 180);
        app.text("Комбо x" + Math.min(3, 1 + runState.getCombo()), 28, 205);

        for (int i = 0; i < 3; i++) {
            float hx = ((GravityShooter) app).logicalWidth() - 110 - i * 35;
            float hy = 45;
            float size = 40;

            if (healthSprite != null) {
                if (i < player.getLives()) {
                    app.tint(0, 220, 120, 255);
                } else {
                    app.tint(80, 80, 80, 90);
                }
                app.imageMode(PConstants.CENTER);
                app.image(healthSprite, hx, hy, size, size);
                app.noTint();
            } else {
                app.fill(i < player.getLives() ? app.color(255, 0, 0) : app.color(80));
                app.circle(hx, hy, 23);
            }
        }

        app.fill(120, 180, 255);
        app.textSize(18);
        app.text("Скорость: " + nf(runState.getWorldSpeed(), 1, 1), ((GravityShooter) app).logicalWidth() - 197, 77);

        app.textAlign(PConstants.RIGHT, PConstants.CENTER);
        app.textSize(14);
        if (player.getTripleShotRemaining() > 0) {
            app.fill(205, 145, 255);
            app.text("Тройной выстрел " + nf(player.getTripleShotRemaining(), 1, 1) + "с", ((GravityShooter) app).logicalWidth() - 25, 112);
        }
        if (runState.getTimeSlowRemaining() > 0) {
            app.fill(90, 215, 255);
            app.text("Замедление " + nf(runState.getTimeSlowRemaining(), 1, 1) + "с", ((GravityShooter) app).logicalWidth() - 25, 132);
        }
        if (player.getRapidFireRemaining() > 0) {
            app.fill(255, 175, 80);
            app.text("Скорострельность ×3 " + nf(player.getRapidFireRemaining(), 1, 1) + "с",
                ((GravityShooter) app).logicalWidth() - 25, 152);
        }
        app.popStyle();
    }
}

// ================== РИСОВАНИЕ GAMEOVER ==================
/** Отрисовывает экран завершения забега с итоговыми показателями. */
public void drawGameOver(RunState runState) {
    background(0, 0, 0, 220);
    fill(255, 60, 80);
    textAlign(CENTER, CENTER);
    textSize(64);
    text("ЗАБЕГ ОКОНЧЕН", logicalWidth()/2, logicalHeight()/2 - 120);

    fill(255);
    textSize(28);
    text("Дистанция: " + nf(runState.getDistance(), 1, 1) + " м", logicalWidth()/2, logicalHeight()/2 - 30);
    text("Очки: " + round(runState.getScore()), logicalWidth()/2, logicalHeight()/2 + 10);

    textSize(20);
    fill(180);
    textAlign(CENTER, CENTER);
    text("ЛКМ — повторить   |   ПКМ — в меню", logicalWidth()/2, logicalHeight()/2 + 140);
}
