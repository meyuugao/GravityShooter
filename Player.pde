class Player {
    final float BODY_WIDTH = 40;
    final float STANDING_HEIGHT = 50;
    final float CROUCH_HEIGHT = 40;

    final float MOVE_SPEED = 260; //Скорость горизонтального перемещения
    final float LEFT_MARGIN = 80; //Немного не доходит до левого края экрана
    final float MIDDLE_GAP = 40; //Немного не доходит до середины экрана
    final float DAMAGE_COOLDOWN = 1.0f; //Пауза между получениями урона, сек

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
    ArrayList<TrailParticle> trailParticles = new ArrayList<>();
    float trailSpawnTimer = 0;
    final float TRAIL_SPAWN_INTERVAL = 0.05;

    boolean footstepsActive = false; //Играет ли сейчас звук шагов

    boolean moveLeft = false; //Зажата ли клавиша движения влево
    boolean moveRight = false; //Зажата ли клавиша движения вправо

    float immunityTimer = 0; //Оставшееся время неуязвимости после врезания
    float damageTimer = 0; //Кулдаун получения урона от дронов

    Player(float x, float y) {
        this.x = x;
        this.y = y;

        idleAnimator = new Animator(idleFrames, 150); //Смена кадра каждые 150 мс
        jumpAnimator = new Animator(jumpFrames, 100);
        crouchAnimator = new Animator(crouchFrames, 100);

        currentAnimator = idleAnimator;
    }
    void updateTrail(float dt) {
    // 1. Спавн новой частицы, если пришло время
    trailSpawnTimer -= dt;
    if (trailSpawnTimer <= 0) {
            // Цвет как у игрока (зависит от гравитации)
            color trailColor = gravityDirection == Direction.DOWN
                ? color(75, 185, 240)
                : color(255, 170, 80);

            // Смещение «позади» игрока — противоположно направлению движения
            float offsetX = 0;
            if (moveRight) offsetX = -BODY_WIDTH * 0.4;
            else if (moveLeft) offsetX = BODY_WIDTH * 0.4;

            // Небольшой случайный разброс, чтобы след не был «линейкой»
            offsetX += random(-4, 4);
            float offsetY = random(-BODY_WIDTH * 0.4, BODY_WIDTH * 0.4);
            float size = random(8, 14);

            trailParticles.add(new TrailParticle(x + offsetX, y + offsetY, size, trailColor));
        trailSpawnTimer = TRAIL_SPAWN_INTERVAL;
    }

    // 2. Обновляем существующие, удаляем умершие
    for (int i = trailParticles.size() - 1; i >= 0; i--) {
        TrailParticle p = trailParticles.get(i);
        p.update(dt);
        if (p.isDead()) trailParticles.remove(i);
    }
}

    void renderTrail() {
        for (TrailParticle p : trailParticles) {
            p.render();
        }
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

        if (damageTimer > 0) {
            damageTimer -= deltaTime; //Кулдаун получения урона от дронов

            if (damageTimer < 0) damageTimer = 0;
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

        updateAnimation(deltaTime); //Смена анимации и звука по состоянию игрока
    }

    void updateAnimation(float deltaTime) { //Выбор анимации и звука шагов по состоянию игрока
        if (crouching && grounded) {
            if (currentAnimator != crouchAnimator) {
                currentAnimator = crouchAnimator;
                currentAnimator.reset();
            }

            stopFootsteps(); //В приседе тихо
        } else if (!grounded) {
            if (currentAnimator != jumpAnimator) {
                currentAnimator = jumpAnimator;
                currentAnimator.reset();
            }

            stopFootsteps(); //В воздухе тихо
        } else {
            if (currentAnimator != idleAnimator) {
                currentAnimator = idleAnimator;
                currentAnimator.reset();
            }

            startFootsteps(); //На земле играет звук шагов
        }

        if (currentAnimator != null) {
            currentAnimator.update();
        }
        updateTrail(deltaTime);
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

    void takeDamage(int amount) { //Получение урона, снижает жизни с кулдауном
        if (damageTimer > 0 || isImmune()) return;
        
         if (hitSound != null) {
        hitSound.rate(random(0.95, 1.05));  // лёгкая вариативность высоты
        hitSound.play();
    }

        lives -= amount; //Уменьшаем жизни
        damageTimer = DAMAGE_COOLDOWN; //Кулдаун между получения урона
    }

    void flipGravity() {
        gravityDirection = (gravityDirection == Direction.UP ? Direction.DOWN : Direction.UP);
        grounded = false;
        stopFootsteps();
        gravityFlash = 60;   // вспышка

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

    void render() {
    noStroke();

    // Если активна неуязвимость — включаем мигание
    if (isImmune()) {
        // Частота мигания: ~10 раз в секунду (период 0.1 с)
        // Используем синус для плавного «дыхания» прозрачности
        float blink = 0.5 + 0.5 * sin(millis() * 0.03);
        float alpha = 80 + 175 * blink;
        tint(255, alpha);
    }

    if (currentAnimator != null && currentAnimator.getCurrentFrame() != null) {
        pushMatrix();
        translate(x, y);

        if (gravityDirection == Direction.UP) {
            scale(1, -1);
        }

        imageMode(CENTER);
        image(currentAnimator.getCurrentFrame(), 0, 0, BODY_WIDTH, bodyHeight());
        popMatrix();
    } else {
        fill(gravityDirection == Direction.DOWN ? color(75, 185, 240) : color(255, 170, 80));
        rect(x, y, BODY_WIDTH, bodyHeight(), 8);
    }

    noTint();     //сбрасываем прозрачность
    }

    void render() {
        noStroke();

        if (currentAnimator != null && currentAnimator.getCurrentFrame() != null) {
            pushMatrix();
            translate(x, y);

            if (gravityDirection == Direction.UP) {
                scale(1, -1); //Переворачиваем спрайт по вертикали
            }

            imageMode(CENTER);
            image(currentAnimator.getCurrentFrame(), 0, 0, BODY_WIDTH, bodyHeight());
            popMatrix();
        } else {
            fill(gravityDirection == Direction.DOWN ? color(75, 185, 240) : color(255, 170, 80));
            rect(x, y, BODY_WIDTH, bodyHeight(), 8);
        }

        if (isImmune()) {
            // TODO(contract): blink-animation
        }
    }
}
