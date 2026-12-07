class Hud {
    void draw() {
        fill(240);
        noStroke();
    
        text("SPACE / UP - Jump", 24, 24);
        text("DOWN / S - Crouch", 24, 48);
        text("RMB - Change gravity", 24, 72);
        text("Gravity: " + (player.gravityDirection == Direction.DOWN ? "DOWN" : "UP"), 24, 108);
        text("FrameRate: " + Math.round(frameRate), 24, 120);
    }
}
