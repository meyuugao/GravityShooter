/** Отображение игровых показателей и состояния забега. */
class Hud {
    // Внешние зависимости
    private final PApplet app; // Контекст Processing для отрисовки интерфейса.
    private final RunState runState; // Источник показателей текущего забега.
    private final Player player; // Источник количества оставшихся жизней.
    private final PImage healthSprite; // Изображение иконки здоровья.

    private final PApplet app;
    private final RunState runState;
    private final Player player;
    private final PImage healthSprite;

    public Hud(PApplet app, RunState runState, Player player, PImage healthSprite) {
        this.app = app;
        this.runState = runState;
        this.player = player;
        this.healthSprite = healthSprite;
    }

    public void draw() {
        app.textAlign(PConstants.CENTER, PConstants.CENTER);
        app.fill(255);
        app.textSize(20);
        app.noStroke();

        app.text("SPACE / UP - Jump", 115, 45);
        app.text("DOWN / S - Crouch", 115, 70);
        app.text("A/D or Arrows - Move", 325, 45);
        app.text("RMB - Change gravity", 325, 70);

        app.textSize(18);
        app.text("Dist: " + app.nf(runState.getDistance(), 1, 1) + " m", 77, 125);
        app.text("Score: " + app.round(runState.getScore()), 68, 150);
        app.text("Kills: " + runState.getKillCount(), 63, 175);
        app.text("Combo x" + runState.getCombo(), 77, 200);

        for (int i = 0; i < 3; i++) {
            float hx = app.width - 110 - i * 35;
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
        app.text("Speed: " + app.nf(runState.getWorldSpeed(), 1, 1), app.width - 138, 70);
    }
}

// ================== РИСОВАНИЕ GAMEOVER ==================
public void drawGameOver(RunState runState) {
    background(0, 0, 0, 220);
    fill(255, 60, 80);
    textAlign(CENTER, CENTER);
    textSize(64);
    text("GAME OVER", width/2, height/2 - 120);

    fill(255);
    textSize(28);
    text("Дистанция: " + nf(runState.getDistance(), 1, 1) + " m", width/2, height/2 - 30);
    text("Очки: " + round(runState.getScore()), width/2, height/2 + 10);

    textSize(20);
    fill(180);
    textAlign(CENTER, CENTER);
    text("ЛКМ — новый забег   |   ПКМ — в главное меню", width/2, height/2 + 140);
}
