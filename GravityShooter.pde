final float CEILING_Y = 100;
final float FLOOR_Y = 500;

final float GRAVITY = 1800;
final float JUMP_SPEED = 650;

Player player;

boolean jumpKeyHeld = false;

int previousFrameMillis;


void settings() {
    size(1000, 650);
}

void setup() {
    frameRate(60);

    rectMode(CENTER);
    textAlign(LEFT, TOP);

    player = new Player(180, FLOOR_Y - 32);

    previousFrameMillis = millis();
}

void draw() {
    int currentTime = millis();
    float dt = min((currentTime - previousFrameMillis) / 1000.0, 0.05);

    previousFrameMillis = currentTime;

    background(12, 16, 24);

    player.update(dt);

    drawWorld();
    player.render();
    drawHud();
}

void drawWorld() {
    noStroke();
    fill(35, 43, 55);

    rect(width / 2, CEILING_Y / 2, width, CEILING_Y);
    rect(width / 2, (FLOOR_Y + height) / 2, width, height - FLOOR_Y);

    stroke(100, 180, 220);
    strokeWeight(4);

    line(0, CEILING_Y, width, CEILING_Y);
    line(0, FLOOR_Y, width, FLOOR_Y);
}

void drawHud() {
    fill(240);
    noStroke();

    text("SPACE / UP - Jump", 24, 24);
    text("DOWN / S - Crouch", 24, 48);
    text("RMB - Change gravity", 24, 72);
    text("Gravity: " + (player.gravityDirection == 1 ? "DOWN" : "UP"), 24, 108);
}

void keyPressed() {
    if (isJumpKey() && !jumpKeyHeld) {
        player.jump();
        jumpKeyHeld = true;
    }

    if (isCrouchKey()) {
        player.crouchKeyPressed();
    }
}

void keyReleased() {
    if (isJumpKey()) {
        jumpKeyHeld = false;
    }
}

boolean isJumpKey() {
    return key == ' ';
}

boolean isCrouchKey() {
    return key == 's' || key == 'S' || key == 'ы' || key == 'Ы';
}

void mousePressed() {
    if (mouseButton == RIGHT) {
        player.flipGravity();
    }
}
