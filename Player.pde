/** Игрок: управление перемещением, гравитацией, столкновениями, анимацией и визуальным следом. */
class Player {
    private static final float GRAVITY = 1800;
    private static final float JUMP_SPEED = 650;
    private static final float OBSTACLE_IMMUNITY_TIME = 0.5f;
    private static final float GRAVITY_FLASH_FADE_SPEED = 400.0f;
    private final PApplet app;
    private final Audio audio;
    private final float ceilingY;
    private final float floorY;
    private int lives = 3;
    private float gravityFlash = 0;
    public static final float BODY_WIDTH = 40;
    public static final float STANDING_HEIGHT = 50;
    public static final float CROUCH_HEIGHT = 40;

    public static final float MOVE_SPEED = 260; //Скорость горизонтального перемещения
    public static final float LEFT_MARGIN = 80; //Немного не доходит до левого края экрана
    public static final float MIDDLE_GAP = 40; //Немного не доходит до середины экрана
    public static final float DAMAGE_COOLDOWN = 1.0f; //Пауза между получениями урона, сек

    public static final float TRAIL_SPAWN_INTERVAL = 0.05;

    private final Animator idleAnimator;
    private final Animator jumpAnimator;
    private final Animator crouchAnimator;
    private final ArrayList<TrailParticle> trailParticles = new ArrayList<>();

    private float x;
    private float y;
    private float velocityY = 0;
    private float trailSpawnTimer = 0;
    private float immunityTimer = 0; // Оставшееся время неуязвимости после врезания
    private float damageTimer = 0; // Кулдаун получения урона от дронов

    private Direction gravityDirection = Direction.DOWN;
    private Animator currentAnimator;

    private boolean crouching = false;
    private boolean grounded = true;
    private boolean footstepsActive = false; // Играет ли сейчас звук шагов
    private boolean moveLeft = false; // Зажата ли клавиша движения влево
    private boolean moveRight = false; // Зажата ли клавиша движения вправо

    public Player(PApplet app, Audio audio, float x, float y, float ceilingY, float floorY,
                  PImage[] idleFrames, PImage[] jumpFrames, PImage[] crouchFrames) {
        this.app = app;
        this.audio = audio;
        this.x = x;
        this.y = y;
        this.ceilingY = ceilingY;
        this.floorY = floorY;
        idleAnimator = idleFrames == null ? null : new Animator(app, idleFrames, 150);
        jumpAnimator = jumpFrames == null ? null : new Animator(app, jumpFrames, 100);
        crouchAnimator = crouchFrames == null ? null : new Animator(app, crouchFrames, 100);
        currentAnimator = idleAnimator;
    }

    public float getX() { return x; }
    public float getY() { return y; }
    public Direction getGravityDirection() { return gravityDirection; }
    public int getLives() { return lives; }
    public float getGravityFlash() { return gravityFlash; }
    public void setMovingLeft(boolean moving) { moveLeft = moving; }
    public void setMovingRight(boolean moving) { moveRight = moving; }
    public void updateGravityFlash(float deltaTime) {
        gravityFlash = Math.max(0, gravityFlash - GRAVITY_FLASH_FADE_SPEED * deltaTime);
    }
    /** Создаёт частицы с заданным интервалом и удаляет частицы, исчерпавшие время жизни. */
    public void updateTrail(float dt) {
        // 1. Спавн новой частицы, если пришло время
        trailSpawnTimer -= dt;
        if (trailSpawnTimer <= 0) {
            // Цвет как у игрока (зависит от гравитации)
            color trailColor = gravityDirection == Direction.DOWN
                ? app.color(75, 185, 240)
                : app.color(255, 170, 80);

            // Смещение «позади» игрока — противоположно направлению движения
            float offsetX = 0;
            if (moveRight) offsetX = -BODY_WIDTH * 0.4;
            else if (moveLeft) offsetX = BODY_WIDTH * 0.4;

            // Небольшой случайный разброс, чтобы след не был «линейкой»
            offsetX += app.random(-4, 4);
            float offsetY = app.random(-BODY_WIDTH * 0.4, BODY_WIDTH * 0.4);
            float size = app.random(8, 14);

            trailParticles.add(new TrailParticle(app, x + offsetX, y + offsetY, size, trailColor));
            trailSpawnTimer = TRAIL_SPAWN_INTERVAL;
        }

        // 2. Обновляем существующие, удаляем умершие
        for (int i = trailParticles.size() - 1; i >= 0; i--) {
            TrailParticle p = trailParticles.get(i);
            p.update(dt);
            if (p.isDead()) trailParticles.remove(i);
        }
    }

    public void renderTrail() {
        for (TrailParticle p : trailParticles) {
            p.render();
        }
    }

    public float bodyHeight() {
        return crouching ? CROUCH_HEIGHT : STANDING_HEIGHT;
    }

    public void update(float deltaTime) {
        float height = bodyHeight();

        if (moveLeft) x -= MOVE_SPEED * deltaTime; //Перемещение влево при зажатой клавише
        if (moveRight) x += MOVE_SPEED * deltaTime; //Перемещение вправо при зажатой клавише

        x = app.constrain(x, LEFT_MARGIN, app.width / 2.0f - MIDDLE_GAP); //Держим игрока между левым краем и серединой экрана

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

        if (top <= ceilingY) {
            y = ceilingY + height / 2;

            if (velocityY < 0) velocityY = 0;

            if (gravityDirection == Direction.UP) grounded = true;
        }

        if (bottom >= floorY) {
            y = floorY - height / 2;

            if (velocityY > 0) velocityY = 0;

            if (gravityDirection == Direction.DOWN) grounded = true;
        }

        updateAnimation(deltaTime); //Смена анимации и звука по состоянию игрока
        updateGravityFlash(deltaTime);
    }

    public void updateAnimation(float deltaTime) { //Выбор анимации и звука шагов по состоянию игрока
        if (crouching && grounded) {
            if (currentAnimator != crouchAnimator) {
                currentAnimator = crouchAnimator;
                if (currentAnimator != null) currentAnimator.reset();
            }

            stopFootsteps(); //В приседе тихо
        } else if (!grounded) {
            if (currentAnimator != jumpAnimator) {
                currentAnimator = jumpAnimator;
                if (currentAnimator != null) currentAnimator.reset();
            }

            stopFootsteps(); //В воздухе тихо
        } else {
            if (currentAnimator != idleAnimator) {
                currentAnimator = idleAnimator;
                if (currentAnimator != null) currentAnimator.reset();
            }

            startFootsteps(); //На земле играет звук шагов
        }

        if (currentAnimator != null) {
            currentAnimator.update();
        }
        updateTrail(deltaTime);
    }

    public void jump() {
        if (!grounded) {
            return;
        }

        velocityY = -gravityDirection.value * JUMP_SPEED;
        grounded = false;
    }

    public void hitObstacle() { //Врезание в стену, полсекунды иммунитета и проход насквозь
        immunityTimer = OBSTACLE_IMMUNITY_TIME;
    }

    public boolean isImmune() { //Проверка неуязвимости
        return immunityTimer > 0;
    }

    public boolean canTakeDamage() {
        return damageTimer <= 0 && !isImmune() && lives > 0;
    }

    public boolean takeDamage(int amount) { //Получение урона, снижает жизни с кулдауном
        if (amount <= 0 || !canTakeDamage()) return false;

        if (audio != null) audio.playHit();
        lives = Math.max(0, lives - amount);
        damageTimer = DAMAGE_COOLDOWN;
        return true;
    }

    public void flipGravity() {
        gravityDirection = (gravityDirection == Direction.UP ? Direction.DOWN : Direction.UP);
        grounded = false;
        stopFootsteps();
        gravityFlash = 60;   // вспышка

    }

    public void crouchKeyPressed() {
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

    public void startFootsteps() {
        if (footstepsActive || audio == null) return;

        audio.startFootsteps();
        footstepsActive = true;
    }

    public void stopFootsteps() {
        if (!footstepsActive || audio == null) return;

        audio.stopFootsteps();
        footstepsActive = false;
    }

    public void render() {
        app.noStroke();

        // Если активна неуязвимость — включаем мигание
        if (isImmune()) {
            // Частота мигания: ~10 раз в секунду (период 0.1 с)
            // Используем синус для плавного «дыхания» прозрачности
            float blink = 0.5 + 0.5 * (float) Math.sin(app.millis() * 0.03);
            float alpha = 80 + 175 * blink;
            app.tint(255, alpha);
        }

        if (currentAnimator != null && currentAnimator.getCurrentFrame() != null) {
            app.pushMatrix();
            app.translate(x, y);

            if (gravityDirection == Direction.UP) {
                app.scale(1, -1);
            }

            app.imageMode(CENTER);
            app.image(currentAnimator.getCurrentFrame(), 0, 0, BODY_WIDTH, bodyHeight());
            app.popMatrix();
        } else {
            app.fill(gravityDirection == Direction.DOWN ? app.color(75, 185, 240) : app.color(255, 170, 80));
            app.rect(x, y, BODY_WIDTH, bodyHeight(), 8);
        }

        app.noTint();     //сбрасываем прозрачность
    }
}
