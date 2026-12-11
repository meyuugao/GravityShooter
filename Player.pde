class Player {
    final float BODY_WIDTH = 40;
    final float STANDING_HEIGHT = 50;
    final float CROUCH_HEIGHT = 40;

    final float MOVE_SPEED = 260; //Скорость горизонтального перемещения
    final float LEFT_MARGIN = 80; //Немного не доходит до левого края экрана
    final float MIDDLE_GAP = 40; //Немного не доходит до середины экрана

    float x;
    float y;

    float velocityY = 0;

    Direction gravityDirection = Direction.DOWN;

    boolean crouching = false;
    boolean grounded = true;
    Animator currentAnimator;
    Animator idleAnimator;
    Animator jumpAnimator;
    Animator crouchAnimator;

    boolean moveLeft = false; //Зажата ли клавиша движения влево
    boolean moveRight = false; //Зажата ли клавиша движения вправо

    float immunityTimer = 0; //Оставшееся время неуязвимости после врезания


    Player(float x, float y) {
        this.x = x;
        this.y = y;
        idleAnimator = new Animator(idleFrames, 150); // Смена кадра каждые 150 мс
        jumpAnimator = new Animator(jumpFrames, 100);
        crouchAnimator = new Animator(crouchFrames, 40, false);
        
        currentAnimator = idleAnimator;
    }

    float bodyHeight() {
        return crouching ? CROUCH_HEIGHT : STANDING_HEIGHT;
    }

    void update(float deltaTime) {
        float height = bodyHeight();

        if (moveLeft) x -= MOVE_SPEED * deltaTime; //Перемещение влево при зажатой клавише
        if (moveRight) x += MOVE_SPEED * deltaTime; //Перемещение вправо при зажатой клавише

        x = constrain(x, LEFT_MARGIN, width / 2.0f - MIDDLE_GAP); //Держим игрока между левым краем и серединой экрана

        if (immunityTimer > 0) {
            immunityTimer -= deltaTime; //Иммунитет после врезания в стену

            if (immunityTimer < 0) immunityTimer = 0;
        }

        velocityY += GRAVITY * gravityDirection.value * deltaTime;
        y += velocityY * deltaTime;

        grounded = false;

        float top = y - height / 2;
        float bottom = y + height / 2;
        
         

        if (top <= CEILING_Y) {
            y = CEILING_Y + height / 2;

            if (velocityY < 0) velocityY = 0;

            if (gravityDirection == Direction.UP) grounded = true;
        }

        if (bottom >= FLOOR_Y) {
            y = FLOOR_Y - height / 2;

            if (velocityY > 0) velocityY = 0;

            if (gravityDirection == Direction.DOWN) grounded = true;
        }
         if (crouching && grounded) {
    if (currentAnimator != crouchAnimator) {
        currentAnimator = crouchAnimator;
        currentAnimator.reset();
    }
    stopFootsteps();                              // присед — тихо
} else if (!grounded) {
    if (currentAnimator != jumpAnimator) {
        currentAnimator = jumpAnimator;
        currentAnimator.reset();
    }
    stopFootsteps();                              // в воздухе — тихо
} else {
    if (currentAnimator != idleAnimator) {
        currentAnimator = idleAnimator;
        currentAnimator.reset();
    }
    startFootsteps();                             // на земле в покое/беге — звук
}

if (currentAnimator != null) {
    currentAnimator.update();
}
    }

    void jump() {
        if (!grounded) {
            return;
        }

        velocityY = -gravityDirection.value * JUMP_SPEED;
        grounded = false;
    }

    void hitObstacle() { //Врезание в стену, полсекунды иммунитета и проход насквозь
        immunityTimer = OBSTACLE_IMMUNITY_TIME;
    }

    boolean isImmune() { //Проверка неуязвимости
        return immunityTimer > 0;
    }

    void flipGravity() {
        gravityDirection = (gravityDirection == Direction.UP ? Direction.DOWN : Direction.UP);
        grounded = false;
        stopFootsteps();
    }

    void crouchKeyPressed() {
        float oldHeight = bodyHeight();

        crouching = !crouching;

        float newHeight = bodyHeight();

        if (grounded) {
            float difference = oldHeight - newHeight;

            if (gravityDirection == Direction.DOWN) {
                y += difference / 2;
            } else {
                y -= difference / 2;
            }
        }
    }

    void render() {
    noStroke();
    if (currentAnimator != null && currentAnimator.getCurrentFrame() != null) {
        pushMatrix();
        translate(x, y);
        if (gravityDirection == Direction.UP) {
            scale(1, -1); // переворачиваем по вертикали
        }
        imageMode(CENTER);
        image(currentAnimator.getCurrentFrame(), 0, 0, BODY_WIDTH, bodyHeight());
        popMatrix();
    } else {
        fill(gravityDirection == Direction.DOWN ? color(75, 185, 240) : color(255, 170, 80));
        rect(x, y, BODY_WIDTH, bodyHeight(), 8);
    }

    if (isImmune() && frameCount % 10 < 5) { //Мигание игрока, пока действует иммунитет
        noStroke();
        noFill();
        stroke(255, 255, 255, 160);
        strokeWeight(2);

        rect(x, y, BODY_WIDTH + 12, bodyHeight() + 12, 10);
        noStroke();
    }
}
 boolean footstepsActive = false;

    void startFootsteps() {
        if (footstepsActive || footstepSound == null) return;
        footstepSound.loop();          
        footstepsActive = true;
    }

    void stopFootsteps() {
        if (!footstepsActive || footstepSound == null) return;
        footstepSound.stop();
        footstepsActive = false;
    }
}
