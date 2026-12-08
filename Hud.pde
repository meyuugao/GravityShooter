class Hud {
    int killCount = 0; //Счётчик убитых врагов


    void addKill() { //Увеличение счётчика убийств
        killCount++;
    }

    void draw() {
        fill(240);
        noStroke();

        text("SPACE / UP - Jump", 24, 24);
        text("DOWN / S - Crouch", 24, 48);
        text("A/D or Arrows - Move", 24, 72);
        text("RMB - Change gravity", 24, 84);
        text("LMB - Kill drone (debug)", 24, 96);
        text("Gravity: " + (player.gravityDirection == Direction.DOWN ? "DOWN" : "UP"), 24, 120);
        text("FrameRate: " + Math.round(frameRate), 24, 132);
        text("Kills: " + killCount, 24, 144);
    }
}
