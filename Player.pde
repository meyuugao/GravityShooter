/** Игрок: управление перемещением, гравитацией, столкновениями, анимацией и визуальным следом. */
class Player {
    private int skinColor = 0xFFFFFFFF;
    // Константы физики и поведения
    private static final float GRAVITY = 1800; // Ускорение свободного падения, пиксели/с².
    private static final float JUMP_SPEED = 650; // Начальная скорость прыжка, пиксели/с.
    public static final float MAX_JUMP_HEIGHT = JUMP_SPEED * JUMP_SPEED / (2.0f * GRAVITY); // Максимальная высота прыжка, пиксели.
    private static final float OBSTACLE_IMMUNITY_TIME = 0.5f; // Длительность неуязвимости после столкновения со стеной, с.
    private static final float GRAVITY_FLASH_FADE_SPEED = 400.0f; // Скорость затухания вспышки смены гравитации, ед./с.
    public static final float BODY_WIDTH = 40; // Ширина тела игрока, пиксели.
    public static final float STANDING_HEIGHT = 50; // Высота тела игрока стоя, пиксели.
    public static final float CROUCH_HEIGHT = 40; // Высота тела игрока в приседе, пиксели.
    public static final float MOVE_SPEED = 260; // Горизонтальная скорость движения, пиксели/с.
    public static final float LEFT_MARGIN = 80; // Минимальная координата X игрока, пиксели.
    public static final float MIDDLE_GAP = 40; // Отступ игрока от середины экрана, пиксели.
    public static final float DAMAGE_COOLDOWN = 1.0f; // Интервал между получениями урона, с.
    public static final float TRAIL_SPAWN_INTERVAL = 0.05f; // Интервал создания частиц следа, с.

    // Внешние зависимости
    private final PApplet app; // Контекст Processing для физики и отрисовки.
    private final Audio audio; // Аудиосистема для звука шагов и получения урона.

    // Неизменяемые границы игрового поля
    private final float ceilingY; // Координата линии потолка, пиксели.
    private final float floorY; // Координата линии пола, пиксели.
    private final float logicalWidth;

    // Ресурсы анимации и коллекция частиц
    private final Animator idleAnimator; // Анимация спокойного состояния.
    private final Animator jumpAnimator; // Анимация прыжка.
    private final Animator crouchAnimator; // Анимация приседания.
    private final Animator uniqueIdleAnimator;
    private final Animator uniqueJumpAnimator;
    private final Animator uniqueCrouchAnimator;
    private boolean uniqueSkinSelected;
    private final ArrayList<TrailParticle> trailParticles = new ArrayList<>(); // Активные частицы визуального следа.

    // Внутреннее состояние положения и физики
    private float x; // Координата центра игрока по горизонтали, пиксели.
    private float y; // Координата центра игрока по вертикали, пиксели.
    private float velocityY = 0; // Вертикальная скорость игрока, пиксели/с.
    private int lives = 3; // Оставшееся количество жизней.
    private float gravityFlash = 0; // Текущая интенсивность вспышки смены гравитации, ед.
    private float trailSpawnTimer = 0; // Время до создания следующей частицы следа, с.
    private float immunityTimer = 0; // Оставшееся время неуязвимости после столкновения со стеной, с.
    private float damageTimer = 0; // Оставшееся время защиты от повторного получения урона, с.
    private float tripleShotTimer = 0; // Оставшееся время тройного выстрела, с.
    private boolean extractionInvulnerable = false; // Неуязвимость на этапе сюжетного извлечения.
    private Direction gravityDirection = Direction.DOWN; // Текущее направление действия гравитации.
    private Animator currentAnimator; // Анимация, выбранная для текущего состояния игрока.

    // Внутреннее состояние управления
    private boolean crouching = false; // Находится ли игрок в приседе.
    private boolean grounded = true; // Стоит ли игрок на полу или потолке.
    private boolean footstepsActive = false; // Воспроизводится ли звук шагов.
    private boolean moveLeft = false; // Удерживается ли команда движения влево.
    private boolean moveRight = false; // Удерживается ли команда движения вправо.

    /** Создаёт игрока с заданными границами уровня и кадрами анимации. */
    public Player(PApplet app, Audio audio, float x, float y, float ceilingY, float floorY,
                  float logicalWidth, PImage[] idleFrames, PImage[] jumpFrames, PImage[] crouchFrames,
                  PImage[] uniqueIdleFrames, PImage[] uniqueJumpFrames, PImage[] uniqueCrouchFrames) {
        this.app = app;
        this.audio = audio;
        this.x = x;
        this.y = y;
        this.ceilingY = ceilingY;
        this.floorY = floorY;
        this.logicalWidth = logicalWidth;
        idleAnimator = idleFrames == null ? null : new Animator(app, idleFrames, 150);
        jumpAnimator = jumpFrames == null ? null : new Animator(app, jumpFrames, 100);
        crouchAnimator = crouchFrames == null ? null : new Animator(app, crouchFrames, 100);
        uniqueIdleAnimator = uniqueIdleFrames == null ? null : new Animator(app, uniqueIdleFrames, 150);
        uniqueJumpAnimator = uniqueJumpFrames == null ? null : new Animator(app, uniqueJumpFrames, 100);
        uniqueCrouchAnimator = uniqueCrouchFrames == null ? null : new Animator(app, uniqueCrouchFrames, 100);
        currentAnimator = idleAnimator;
    }

    /** Возвращает горизонтальную координату центра игрока. */
    public float getX() { return x; }
    /** Возвращает вертикальную координату центра игрока. */
    public float getY() { return y; }
    /** Возвращает текущее направление гравитации игрока. */
    public Direction getGravityDirection() { return gravityDirection; }
    /** Возвращает количество оставшихся жизней. */
    public int getLives() { return lives; }
    /** Проверяет, действует ли усиление тройного выстрела. */
    public boolean hasTripleShot() { return tripleShotTimer > 0; }
    /** Возвращает оставшееся время тройного выстрела в секундах. */
    public float getTripleShotRemaining() { return tripleShotTimer; }
    /** Активирует веер из трёх одновременных выстрелов на пять секунд. */
    public void activateTripleShot() { tripleShotTimer = 5.0f; }

    /** Восстанавливает одну жизнь, если игрок ещё не достиг максимума. */
    public boolean healOne() {
        if (lives >= 3) return false;
        lives = Math.min(3, lives + 1);
        return true;
    }
    /** Включает или отключает неуязвимость на этапе сюжетного извлечения. */
    public void setExtractionInvulnerable(boolean value) { extractionInvulnerable = value; }
    /** Сбрасывает все временные усиления игрока. */
    public void clearTemporaryBuffs() {
        tripleShotTimer = 0;
    }
    /** Возвращает текущую интенсивность вспышки смены гравитации. */
    public float getGravityFlash() { return gravityFlash; }
    /** Включает или выключает горизонтальное движение влево. */
    public void setMovingLeft(boolean moving) { moveLeft = moving; }
    /** Включает или выключает горизонтальное движение вправо. */
    public void setMovingRight(boolean moving) { moveRight = moving; }
    /** Уменьшает интенсивность вспышки смены гравитации с течением времени. */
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

    /** Отрисовывает все активные частицы следа игрока. */
    public void renderTrail() {
        for (TrailParticle p : trailParticles) {
            p.render();
        }
    }

    /** Возвращает текущую высоту тела с учётом приседания. */
    public float bodyHeight() {
        return crouching ? CROUCH_HEIGHT : STANDING_HEIGHT;
    }

    /** Обновляет физику, таймеры, анимацию и положение игрока. */
    public void update(float deltaTime) {
        float height = bodyHeight();

        if (moveLeft) x -= MOVE_SPEED * deltaTime; //Перемещение влево при зажатой клавише
        if (moveRight) x += MOVE_SPEED * deltaTime; //Перемещение вправо при зажатой клавише

        x = constrain(x, LEFT_MARGIN, logicalWidth / 2.0f - MIDDLE_GAP); //Держим игрока между левым краем и серединой экрана

        tripleShotTimer = Math.max(0, tripleShotTimer - deltaTime);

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

    /** Выбирает анимацию и синхронизирует звук шагов с состоянием игрока. */
    public void updateAnimation(float deltaTime) {
        if (crouching && grounded) {
            Animator targetAnimator = uniqueSkinSelected ? uniqueCrouchAnimator : crouchAnimator;
            if (currentAnimator != targetAnimator) {
                currentAnimator = targetAnimator;
                if (currentAnimator != null) currentAnimator.reset();
            }

            stopFootsteps(); //В приседе тихо
        } else if (!grounded) {
            Animator targetAnimator = uniqueSkinSelected ? uniqueJumpAnimator : jumpAnimator;
            if (currentAnimator != targetAnimator) {
                currentAnimator = targetAnimator;
                if (currentAnimator != null) currentAnimator.reset();
            }

            stopFootsteps(); //В воздухе тихо
        } else {
            Animator targetAnimator = uniqueSkinSelected ? uniqueIdleAnimator : idleAnimator;
            if (currentAnimator != targetAnimator) {
                currentAnimator = targetAnimator;
                if (currentAnimator != null) currentAnimator.reset();
            }

            startFootsteps(); //На земле играет звук шагов
        }

        if (currentAnimator != null) {
            currentAnimator.update();
        }
        updateTrail(deltaTime);
    }

    /** Запускает прыжок, если игрок находится на полу или потолке. */
    public void jump() {
        if (!grounded) {
            return;
        }

        velocityY = -gravityDirection.value * JUMP_SPEED;
        grounded = false;
    }

    /** Активирует короткую неуязвимость после столкновения со стеной. */
    public void hitObstacle() {
        immunityTimer = OBSTACLE_IMMUNITY_TIME;
    }

    /** Проверяет все источники временной неуязвимости игрока. */
    public boolean isImmune() {
        return extractionInvulnerable || immunityTimer > 0;
    }

    /** Проверяет, может ли игрок получить урон в текущем состоянии. */
    public boolean canTakeDamage() {
        return damageTimer <= 0 && !isImmune() && lives > 0;
    }

    /** Наносит урон с учётом неуязвимости и кулдауна; возвращает true при успешном попадании. */
    public boolean takeDamage(int amount) {
        if (amount <= 0 || !canTakeDamage()) return false;

        if (audio != null) audio.playHit();
        lives = Math.max(0, lives - amount);
        damageTimer = DAMAGE_COOLDOWN;
        return true;
    }

    /** Меняет направление гравитации и сбрасывает состояние опоры. */
    public void flipGravity() {
        gravityDirection = (gravityDirection == Direction.UP ? Direction.DOWN : Direction.UP);
        grounded = false;
        stopFootsteps();
        gravityFlash = 60;   // вспышка

    }

    /** Переключает приседание, сохраняя контакт с полом или потолком. */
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

    /** Запускает звук шагов, если он ещё не активен. */
    public void startFootsteps() {
        if (footstepsActive || audio == null) return;

        audio.startFootsteps();
        footstepsActive = true;
    }

    /** Останавливает звук шагов, если он активен. */
    public void stopFootsteps() {
        if (!footstepsActive || audio == null) return;

        audio.stopFootsteps();
        footstepsActive = false;
    }

    /** Выбирает стандартную или уникальную спрайтовую анимацию игрока. */
    public void setSkin(int skinId) {
        uniqueSkinSelected = skinId == 1 && uniqueIdleAnimator != null
            && uniqueJumpAnimator != null && uniqueCrouchAnimator != null;
        skinColor = 0xFFFFFFFF;
        currentAnimator = crouching && grounded
            ? (uniqueSkinSelected ? uniqueCrouchAnimator : crouchAnimator)
            : (!grounded ? (uniqueSkinSelected ? uniqueJumpAnimator : jumpAnimator)
                : (uniqueSkinSelected ? uniqueIdleAnimator : idleAnimator));
        if (currentAnimator != null) currentAnimator.reset();
    }

    /**
     * Отрисовывает игрока с выбранным цветом и эффектом неуязвимости.
     * Все временные изменения стиля Processing восстанавливаются после вызова.
     */
    public void render() {
        app.pushStyle();
        app.noStroke();

        float alpha = 255;
        if (isImmune()) {
            float blink = 0.5f + 0.5f * (float) Math.sin(app.millis() * 0.03f);
            alpha = 80 + 175 * blink;
        }
        app.tint(skinColor, alpha);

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
            app.fill(skinColor, alpha);
            app.rect(x, y, BODY_WIDTH, bodyHeight(), 8);
        }

        app.popStyle();
    }
}
