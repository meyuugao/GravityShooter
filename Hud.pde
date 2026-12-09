class Hud {
    void draw() {
        fill(255);
        textAlign(LEFT, TOP);
        textSize(20);
        noStroke();
    
        text("SPACE / UP - Jump", 25, 24);
        text("DOWN / S - Crouch", 25, 48);
        text("RMB - Change gravity", 25, 72);
        
        text("SCORE: " + score, 25, 125);
        text("DIST: " + nf(distance, 1, 1) + " m", 25, 150);
        text("COMBO x" + combo, 25, 175);
        /*text("Gravity: " + (player.gravityDirection == Direction.DOWN ? "DOWN" : "UP"), 24, 108);
        text("FrameRate: " + Math.round(frameRate), 24, 120);*/
        
        // жизни
        for (int i = 0; i < 3; i++) {
             fill(i < lives ? color(255, 0, 0) : color(80));
             circle(width - 110 - i*35, 35, 25);
        }
        
        // скорость
        fill(120, 180, 255);
        textSize(16);
        text("SPEED: " + nf(worldSpeed, 1, 1), width - 170, 60);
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
