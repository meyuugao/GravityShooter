/** Отображение игровых показателей и состояния забега. */
class Hud {
    private final RunState runState;
    private final Player player;
    private final PImage healthSprite;

    public Hud(RunState runState, Player player, PImage healthSprite) {
        this.runState = runState;
        this.player = player;
        this.healthSprite = healthSprite;
    }

    // ---- Combo (заглушка для расширения) ----
    // Механика не реализована: combo всегда 1, строка в HUD зарезервирована.
    // План: addCombo() поднимает combo и сбрасывает таймер окна; updateCombo(deltaTime)
    // вызывается из draw() и возвращает combo к 1 по истечении окна.
    public void addCombo() {
        // combo = min(combo + 1, MAX_COMBO); comboWindow = COMBO_WINDOW_SECONDS;
    }

    public void updateCombo(float deltaTime) {
        // if (comboWindow > 0) { comboWindow -= deltaTime; if (comboWindow <= 0) combo = 1; }
    }

    public void draw() {
        fill(255);
        textSize(20);
        noStroke();

        text("SPACE / UP - Jump", 115, 45);
        text("DOWN / S - Crouch", 115, 70);
        text("A/D or Arrows - Move", 325, 45);
        text("RMB - Change gravity", 325, 70);

        textSize(18);
        text("Dist: " + nf(runState.getDistance(), 1, 1) + " m", 77, 125);
        text("Score: " + round(runState.getScore()), 68, 150);
        text("Kills: " + runState.getKillCount(), 63, 175);
        text("Combo x" + runState.getCombo(), 77, 200);

        // жизни
        for (int i = 0; i < 3; i++) {
            float hx = width - 110 - i * 35;
            float hy = 45;
            float size = 40;                    // размер иконки в пикселях

            if (healthSprite != null) {
                if (i < player.getLives()) {
                    tint(0, 220, 120, 255);   // зелёный
                } else {
                    tint(80, 80, 80, 90);     // тёмно-серый
                }
                imageMode(CENTER);
                image(healthSprite, hx, hy, size, size);
                noTint();   // обязательно сбросить, иначе следующий HUD-текст станет тусклым
            } else {
                // ▶ Запасной вариант — старый кружок
                fill(i < player.getLives() ? color(255, 0, 0) : color(80));
                circle(hx, hy, 23);
            }
        }

        // скорость
        fill(120, 180, 255);
        textSize(18);
        text("Speed: " + nf(runState.getWorldSpeed(), 1, 1), width - 138, 70);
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
