class Player {
    final float BODY_WIDTH = 36;
    final float STANDING_HEIGHT = 64;
    final float CROUCH_HEIGHT = 34;

    float x;
    float y;

    float velocityY = 0;

    int gravityDirection = 1;

    boolean crouching = false;
    boolean grounded = true;


    Player(float x, float y) {
        this.x = x;
        this.y = y;
    }

    float bodyHeight() {
        return crouching ? CROUCH_HEIGHT : STANDING_HEIGHT;
    }

    void update(float deltaTime) {
        float height = bodyHeight();

        velocityY += GRAVITY * gravityDirection * deltaTime;
        y += velocityY * deltaTime;

        grounded = false;

        float top = y - height / 2;
        float bottom = y + height / 2;

        if (top <= CEILING_Y) {
            y = CEILING_Y + height / 2;

            if (velocityY < 0) {
                velocityY = 0;
            }

            if (gravityDirection == -1) {
                grounded = true;
            }
        }

        if (bottom >= FLOOR_Y) {
            y = FLOOR_Y - height / 2;

            if (velocityY > 0) {
                velocityY = 0;
            }

            if (gravityDirection == 1) {
                grounded = true;
            }
        }
    }

    void jump() {
        if (!grounded) {
            return;
        }

        velocityY = -gravityDirection * JUMP_SPEED;
        grounded = false;
    }

    void flipGravity() {
        gravityDirection *= -1;
        grounded = false;
    }

    void crouchKeyPressed() {
        float oldHeight = bodyHeight();

        crouching = !crouching;

        float newHeight = bodyHeight();

        if (grounded) {
            float difference = oldHeight - newHeight;

            if (gravityDirection == 1) {
                y += difference / 2;
            } else {
                y -= difference / 2;
            }
        }
    }

    void render() {
        noStroke();
        fill(gravityDirection == 1 ? color(75, 185, 240) : color(255, 170, 80));

        rect(x, y, BODY_WIDTH, bodyHeight(), 8);
    }
}
