class Hud {
    int killCount = 0; //Счётчик убитых врагов


    void addKill() { //Увеличение счётчика убийств
        killCount++;
    }

    void draw() {
        fill(255);
        textSize(20);
        noStroke();
    
        text("SPACE / UP - Jump", 115, 45);
        text("DOWN / S - Crouch", 115, 70);
        text("A/D or Arrows - Move", 325, 45);
        text("RMB - Change gravity", 325, 70);
        
        textSize(18);
        text("Dist: " + nf(distance, 1, 1) + " m", 77, 125);
        text("Score: " + score, 68, 150);
        text("Kills: " + killCount, 63, 175);
        text("Combo x" + combo, 77, 200);
        /*text("Gravity: " + (player.gravityDirection == Direction.DOWN ? "DOWN" : "UP"), 24, 108);
        text("FrameRate: " + Math.round(frameRate), 24, 120);*/
        
        // жизни
        for (int i = 0; i < 3; i++) {
            float hx = width - 110 - i * 35;   
            float hy = 45;
            float size = 40;                    // размер иконки в пикселях

        if (healthSprite != null) {
            if (i < lives) {
            tint(0, 220, 120, 255);   // зелёный
        } else {
            tint(80, 80, 80, 90);     // тёмно-серый
}
        imageMode(CENTER);
        image(healthSprite, hx, hy, size, size);
        noTint();   // обязательно сбросить, иначе следующий HUD-текст станет тусклым
    } else {
        // ▶ Запасной вариант — старый кружок
        fill(i < lives ? color(255, 0, 0) : color(80));
        circle(hx, hy, 23);
    }
}
        
        // скорость
        fill(120, 180, 255);
        textSize(18);
        text("Speed: " + nf(worldSpeed, 1, 1), width - 138, 70);
    }
}

// ================== РИСОВАНИЕ GAMEOVER ==================
void drawGameOver() {
    background(0, 0, 0, 220);
    fill(255, 60, 80);
    textAlign(CENTER, CENTER);
    textSize(64);
    text("GAME OVER", width/2, height/2 - 120);
    
    fill(255);
    textSize(28);
    text("Дистанция: " + nf(distance, 1, 1) + " m", width/2, height/2 - 30);
    text("Очки: " + score, width/2, height/2 + 10);
      
    textSize(20);
    fill(180);
    textAlign(CENTER, CENTER);
    text("ЛКМ — новый забег   |   ПКМ — в главное меню", width/2, height/2 + 140);
}
