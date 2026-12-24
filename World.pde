/** Состояние и симуляция игрового мира: сущности, препятствия, декорации и отложенное добавление объектов. */
class World {
    // Константы геометрии и игровой логики
    public static final float CEILING_Y = 100; // Координата линии потолка, пиксели.
    public static final float FLOOR_Y = 500; // Координата линии пола, пиксели.
    private static final int DRONE_CONTACT_DAMAGE = 1; // Урон игроку при касании дрона, единицы здоровья.
    private static final float ENEMY_CONTACT_RADIUS = 24.0f; // Дополнительный радиус проверки касания противника, пиксели.
    private static final int ENEMY_CONTACT_DAMAGE = 1; // Урон игроку при касании противника.
    private static final float RAMMING_SPAWN_MIN_INTERVAL = 3.0f;
    private static final float RAMMING_SPAWN_MAX_INTERVAL = 5.0f;
    private static final float RAMMING_DRONE_CHANCE = 0.25f;
    private static final float ORB_MIN_INTERVAL = 4.5f;
    private static final float ORB_MAX_INTERVAL = 6.5f;
    // Размеры шаров зависят от габаритов и возможностей игрока.
    private static final float ORB_CROUCH_RADIUS =
        Player.BODY_WIDTH * 1.05f
            > (Player.MAX_JUMP_HEIGHT - Player.CROUCH_HEIGHT) / 2.0f + 1.0f
        ? Player.BODY_WIDTH * 1.05f
        : (Player.MAX_JUMP_HEIGHT - Player.CROUCH_HEIGHT) / 2.0f + 1.0f;
    private static final float ORB_JUMP_RADIUS = Player.BODY_WIDTH * 0.7f;
    private static final float ORB_CROUCH_CLEARANCE = 1.0f;
    private static final float PLAYER_SHOT_INTERVAL = 0.35f;
    private static final float ORB_SPAWN_CLEARANCE = 28.0f;
    private static final float ORB_SPAWN_RETRY_INTERVAL = 0.65f;
    private static final int ORB_SPAWN_ATTEMPTS = 16;
    private static final float PLAYER_BULLET_SPEED = 900; // Скорость снаряда игрока, пиксели/с.
    private static final float MIN_BULLET_TARGET_DISTANCE = 1.0f; // Минимальная длина вектора при расчёте направления снаряда, пиксели.
    private static final int STAR_COUNT = 80;
    public static final float PROP_MIN_INTERVAL = 0.7f; // Минимальный интервал появления декораций, с.
    public static final float PROP_MAX_INTERVAL = 2.8f; // Максимальный интервал появления декораций, с.
    public static final float SPAWN_MIN_INTERVAL = 5.0f; // Минимальный интервал появления дронов, с.
    public static final float SPAWN_MAX_INTERVAL = 8.0f; // Максимальный интервал появления дронов, с.
    public static final float SPAWN_OFFSET_X = 40; // Смещение новых объектов за правую границу экрана, пиксели.
    public static final float SPAWN_MARGIN_Y = 60; // Вертикальный отступ точки появления дрона от пола и потолка, пиксели.
    public static final float OBSTACLE_MIN_INTERVAL = 2.0f; // Минимальный интервал появления препятствий, с.
    public static final float OBSTACLE_MAX_INTERVAL = 4.0f; // Максимальный интервал появления препятствий, с.
    public static final float OBSTACLE_WIDTH = 30; // Толщина препятствий, пиксели.
    public static final float OBSTACLE_JUMPABLE_MIN_H = 60; // Минимальная высота перепрыгиваемого препятствия, пиксели.
    public static final float OBSTACLE_JUMPABLE_MAX_H = 80; // Максимальная высота перепрыгиваемого препятствия, пиксели.
    public static final float OBSTACLE_TALL_MIN_H = 150; // Минимальная высота высокого препятствия, пиксели.
    public static final float OBSTACLE_TALL_MAX_H = 280; // Максимальная высота высокого препятствия, пиксели.
    public static final float SPHERE_X_RADIUS = 120; // Максимальное горизонтальное смещение сферы от препятствия, пиксели.
    public static final float SPHERE_OFFSET = 45; // Отступ сферы от линии пола или потолка, пиксели.

    // Внешние зависимости
    private final GravityShooter app; // Контекст Processing для генерации, симуляции и отрисовки мира.
    private final Player player; // Игрок, участвующий в столкновениях и получающий эффекты мира.
    private final RunState runState; // Состояние забега, задающее скорость и сложность.
    private final Audio audio; // Аудиосистема для звуков игровых событий.
    private final GameAssets assets; // Загруженные изображения и кадры анимаций.

    // Внутренние коллекции объектов мира
    private final ArrayList<Prop> props = new ArrayList<>(); // Декоративные объекты фонового слоя.
    private final ArrayList<Star> stars = new ArrayList<Star>();
    private final ArrayList<Entity> entities = new ArrayList<Entity>(); // Активные игровые сущности.
    private final ArrayList<Entity> pendingEntities = new ArrayList<Entity>(); // Очередь добавления сущностей после обхода основного списка.
    private final ArrayList<Obstacle> obstacles = new ArrayList<Obstacle>(); // Активные препятствия.
    private PImage bgGradient;
    private final ArrayList<BuffPickup> pickups = new ArrayList<BuffPickup>(); // Подбираемые усиления.
    private float pickupTimer = 12.0f;
    private boolean extracting = false;

    // Внутренние таймеры генерации
    private float propTimer; // Время до появления следующей декорации, с.
    private float spawnTimer; // Время до появления следующего дрона, с.
    private float obstacleTimer; // Время до появления следующего препятствия, с.
    private float orbTimer;
    private float playerShotCooldown;
    private boolean advancedContentActive;

    private void spawnStars() {
        float lw = app.logicalWidth();
        float lh = app.logicalHeight();
        for (int i = 0; i < STAR_COUNT; i++) stars.add(new Star(app, lw, lh));
    }

    private void spawnProp() {
        PImage[] sprites = assets.getPropSprites();
        if (sprites == null || sprites.length == 0) return;

        PImage sprite = sprites[(int) app.random(sprites.length)];
        if (sprite == null || sprite.width == 0) return;   // ← защита от NPE

        float baseSize = 70;
        float scale = app.random(0.80, 1.15);

        // ▶ Сначала решаем эшелон, потом считаем размеры
        boolean isFar = app.random(1) < 0.5;
        float sizeMul = isFar ? 0.6 : 1.1;
        float parallax = isFar ? app.random(0.25, 0.4) : app.random(0.55, 0.75);

        float w = baseSize * scale * sizeMul;
        float h = w * ((float) sprite.height / sprite.width);   // ← h от финального w

        // ▶ y считаем ПОСЛЕ финальных w,h
        boolean toFloor = app.random(1) < 0.5;
        float y = toFloor
            ? FLOOR_Y - h / 2
            : CEILING_Y + h / 2;

        float x = app.logicalWidth() + w;

        // ▶ flipY = true для потолка
        props.add(new Prop(app, x, y, sprite, w, h, parallax, !toFloor, isFar, runState));
    }

    public World(GravityShooter app, Player player, RunState runState, Audio audio, GameAssets assets) {
        this.app = app;
        this.player = player;
        this.runState = runState;
        this.audio = audio;
        this.assets = assets;

        spawnTimer = SPAWN_MIN_INTERVAL;
        obstacleTimer = OBSTACLE_MIN_INTERVAL;
        propTimer = PROP_MIN_INTERVAL;
        pickupTimer = 12.0f;
    }

    /** Начинает генерацию объектов после экрана ожидания старта. */
    public void beginRun() {
        extracting = false;
        spawnTimer = nextEnemyInterval(false);
        obstacleTimer = app.random(OBSTACLE_MIN_INTERVAL, OBSTACLE_MAX_INTERVAL);
        propTimer = app.random(PROP_MIN_INTERVAL, PROP_MAX_INTERVAL);
        spawnStars();
        buildGradient();
        pickupTimer = app.random(10.0f, 15.0f);
        advancedContentActive = runState.hasAdvancedContent();
        orbTimer = advancedContentActive ? nextOrbInterval() : Float.MAX_VALUE;
        spawnDrone();
        if (runState.getMode() == GameMode.ENDLESS) spawnRammingDrone();
        spawnProp();
        spawnProp();
    }

    /** Обновляет таймеры, спавн, сущности, столкновения и объекты игрового мира. */
    public void update(float deltaTime) {
        playerShotCooldown = Math.max(0, playerShotCooldown - deltaTime);
        if (extracting) return;
        spawnTimer -= deltaTime;

        if (spawnTimer <= 0) {
            float rammingChance = runState.hasAdvancedContent()
                ? (runState.isSecondLocation() ? min(RAMMING_DRONE_CHANCE + 0.15f, 0.65f) : RAMMING_DRONE_CHANCE)
                : 0.0f;
            boolean ramming = app.random(1) < rammingChance;
            if (ramming) spawnRammingDrone();
            else spawnDrone();
            spawnTimer = nextEnemyInterval(ramming);
        }

        if (runState.hasAdvancedContent() && !advancedContentActive) {
            advancedContentActive = true;
            spawnTimer = nextEnemyInterval(false);
            orbTimer = nextOrbInterval();
        }

        // Стены создаются раньше шаров, чтобы проверка учитывала и спавн на этом шаге.
        obstacleTimer -= deltaTime;
        if (obstacleTimer <= 0) {
            spawnObstacle();
            obstacleTimer = app.random(OBSTACLE_MIN_INTERVAL, OBSTACLE_MAX_INTERVAL);
        }

        if (advancedContentActive) {
            orbTimer -= deltaTime;
            if (orbTimer <= 0) {
                orbTimer = spawnElectricalOrb()
                    ? nextOrbInterval()
                    : ORB_SPAWN_RETRY_INTERVAL;
            }
        }

        for (Entity e : entities) {
            e.update(deltaTime); //Обновляем каждую сущность с фиксированным шагом
        }

        flushPendingEntities(); //Пули и взрывы, созданные при update, добавляются после обхода (CME-защита)

        updateBullets(); //Пули: движение, попадания, очистка

        flushPendingEntities(); //Взрывы из updateBullets попадают в entities в этом же кадре

        for (int i = entities.size() - 1; i >= 0; i--) { //Удаляем мёртвых с конца списка
            Entity entity = entities.get(i);
            if (entity.isRemovalReady()) entities.remove(i);
        }

        for (Obstacle o : obstacles) {
            o.update(deltaTime); //Стены едут влево вместе с миром
        }

        for (int i = obstacles.size() - 1; i >= 0; i--) { //Удаляем уехавшие стены
            if (obstacles.get(i).isOffScreen()) obstacles.remove(i);
        }
        propTimer -= deltaTime;
        if (propTimer <= 0) {
            spawnProp();
            propTimer = app.random(PROP_MIN_INTERVAL, PROP_MAX_INTERVAL);
        }

        for (Prop p : props) {
            p.update(deltaTime);
        }
        for (int i = props.size() - 1; i >= 0; i--) {
            if (props.get(i).isOffScreen()) props.remove(i);
        }

        updateStars(deltaTime);

        updatePickups(deltaTime);
    }

    private void updatePickups(float dt) {
        int runs = app.progression.getCompletedRuns();
        if (runs >= 2) {
            pickupTimer -= dt;
            if (pickupTimer <= 0) {
                spawnPickup(runs);
                pickupTimer = app.random(12.0f, 18.0f);
            }
        }
        for (int i = pickups.size() - 1; i >= 0; i--) {
            BuffPickup pickup = pickups.get(i);
            pickup.update(dt, runState.getWorldSpeed());
            boolean overlapsPlayer = dist(
                player.getX(), player.getY(), pickup.getX(), pickup.getY()
            ) <= pickup.getRadius() + 22.0f;

            if (overlapsPlayer) {
                boolean collected;
                switch (pickup.getType()) {
                    case HEALTH:
                        collected = player.healOne();
                        break;
                    case TRIPLE_SHOT:
                        player.activateTripleShot();
                        collected = true;
                        break;
                    case TIME_SLOW:
                        runState.activateTimeSlow();
                        collected = true;
                        break;
                    case RAPID_FIRE:
                        player.activateRapidFire();
                        collected = true;
                        break;
                    default:
                        collected = false;
                        break;
                }

                if (collected) pickups.remove(i);
            } else if (pickup.getX() < -40.0f) {
                pickups.remove(i);
            }
        }
    }

    private void spawnPickup(int completedRuns) {
        ArrayList<BuffType> available = new ArrayList<BuffType>();
        if (completedRuns >= 2) available.add(BuffType.HEALTH);
        if (completedRuns >= 3) available.add(BuffType.TRIPLE_SHOT);
        if (completedRuns >= 4 && runState.getWorldSpeed() >= 231.8f) available.add(BuffType.TIME_SLOW);
        if (completedRuns >= 5) available.add(BuffType.RAPID_FIRE);
        if (available.isEmpty()) return;
        BuffType type = available.get((int) app.random(available.size()));
        float y = app.random(150, 455);
        pickups.add(new BuffPickup(
            app, app.logicalWidth() + 35, y, type, assets.getRapidFireBuffSprite()
        ));
    }

    /** Включает фазу очистки: новые объекты больше не появляются. */
    public void beginExtraction() {
        extracting = true;
        spawnTimer = obstacleTimer = propTimer = pickupTimer = Float.MAX_VALUE;
    }

    /** Удаляет ограниченное число объектов за шаг, не создавая тяжёлого кадра. */
    public void updateExtraction() {
        int budget = 4;
        while (budget-- > 0 && !entities.isEmpty()) entities.remove(entities.size() - 1);
        budget = 2;
        while (budget-- > 0 && !obstacles.isEmpty()) obstacles.remove(obstacles.size() - 1);
        budget = 2;
        while (budget-- > 0 && !props.isEmpty()) props.remove(props.size() - 1);
        budget = 4;
        while (budget-- > 0 && !pickups.isEmpty()) pickups.remove(pickups.size() - 1);
        pendingEntities.clear();
    }

    /** Проверяет, завершена ли очистка мира после сюжетного забега. */
    public boolean isCleared() {
        return entities.isEmpty() && obstacles.isEmpty() && props.isEmpty() && pickups.isEmpty() && pendingEntities.isEmpty();
    }

    private void updateStars(float deltaTime) {
        float lw = app.logicalWidth();
        float lh = app.logicalHeight();
        for (Star s : stars) {
            s.x -= s.speed * deltaTime;
            if (s.x < -5) { s.x = lw + 5; s.y = app.random(lh); }
        }
    }

    private void spawnDrone() { //Создание дрона за правым краем экрана
        float x = app.logicalWidth() + SPAWN_OFFSET_X;
        float y = app.random(CEILING_Y + SPAWN_MARGIN_Y, FLOOR_Y - SPAWN_MARGIN_Y);

        entities.add(new Drone(app, x, y, player, runState, this, assets.getDroneFrames(), assets.getDroneDeathFrames()));
    }

    private void spawnRammingDrone() {
        float x = app.logicalWidth() + SPAWN_OFFSET_X;
        float y = app.random(CEILING_Y + SPAWN_MARGIN_Y, FLOOR_Y - SPAWN_MARGIN_Y);
        entities.add(new RammingDrone(app, x, y, player, runState,
            assets.getDroneFrames(), assets.getDroneDeathFrames()));
    }

    /**
     * Создаёт одно из двух электрических препятствий.
     * Шар у головы требует присесть и перекрывает траекторию прыжка;
     * шар у опорной поверхности требует только прыжка.
     */
    private boolean spawnElectricalOrb() {
        boolean crouchRequired = app.random(1) < 0.5f;
        boolean gravityDown = player.getGravityDirection() == Direction.DOWN;
        float gravitySign = gravityDown ? 1.0f : -1.0f;
        float supportY = gravityDown ? FLOOR_Y : CEILING_Y;

        // Шар для приседания висит над игроком: стоя он задевает тело,
        // а прыжка не хватает, чтобы полностью перелететь его.
        // Шар для прыжка касается опорной поверхности и обходится прыжком.
        float radius = crouchRequired ? ORB_CROUCH_RADIUS : ORB_JUMP_RADIUS;
        float supportOffset = crouchRequired
            ? Player.CROUCH_HEIGHT + radius + ORB_CROUCH_CLEARANCE
            : radius;
        float y = supportY - gravitySign * supportOffset;
        float baseX = app.logicalWidth() + SPAWN_OFFSET_X;

        for (int attempt = 0; attempt < ORB_SPAWN_ATTEMPTS; attempt++) {
            float x = baseX + app.random(-SPHERE_X_RADIUS, SPHERE_X_RADIUS);
            if (!isOrbSpawnPositionFree(x, y, radius)) continue;

            entities.add(new ElectricalOrb(app, x, y, runState, radius));
            return true;
        }
        return false;
    }

    /** Не допускает пересечения шара со стеной, другой молнией или гравитационной сферой. */
    private boolean isOrbSpawnPositionFree(float x, float y, float radius) {
        float safeRadius = radius + ORB_SPAWN_CLEARANCE;

        for (Obstacle obstacle : obstacles) {
            float left = obstacle.getX() - obstacle.getWidth() / 2;
            float right = obstacle.getX() + obstacle.getWidth() / 2;
            float top = obstacle.getY() - obstacle.getHeight() / 2;
            float bottom = obstacle.getY() + obstacle.getHeight() / 2;

            float closestX = constrain(x, left, right);
            float closestY = constrain(y, top, bottom);
            float dx = x - closestX;
            float dy = y - closestY;
            if (dx * dx + dy * dy < safeRadius * safeRadius) return false;
        }

        for (Entity entity : entities) {
            if (!entity.participatesInWorld()) continue;
            if (!(entity instanceof ElectricalOrb) && !(entity instanceof GravitySphere)) continue;

            float minimumDistance = radius + entity.getRadius() + ORB_SPAWN_CLEARANCE;
            float dx = x - entity.getX();
            float dy = y - entity.getY();
            if (dx * dx + dy * dy < minimumDistance * minimumDistance) return false;
        }

        return true;
    }

    /** Сокращает интервал спавна противников по мере роста сложности. */
    private float nextEnemyInterval(boolean ramming) {
        float minInterval = ramming ? RAMMING_SPAWN_MIN_INTERVAL : SPAWN_MIN_INTERVAL;
        float maxInterval = ramming ? RAMMING_SPAWN_MAX_INTERVAL : SPAWN_MAX_INTERVAL;
        float locationPressure = runState.isSecondLocation() ? 1.25f : 1.0f;
        float difficultyScale = 1.0f + (runState.getDifficulty() - 1.0f) * 0.55f * locationPressure;
        return app.random(minInterval, maxInterval) / difficultyScale;
    }

    /** Сокращает интервал спавна электрических шаров вместе со сложностью. */
    private float nextOrbInterval() {
        float difficultyScale = 1.0f + (runState.getDifficulty() - 1.0f) * 0.45f;
        return app.random(ORB_MIN_INTERVAL, ORB_MAX_INTERVAL) / difficultyScale;
    }

    private void spawnObstacle() { //Процедурная генерация стены: приклеена к полу или потолку
        float h = app.random(1) < 0.5 //Половина стен перепрыгивается, половина нет
            ? app.random(OBSTACLE_JUMPABLE_MIN_H, OBSTACLE_JUMPABLE_MAX_H)
            : app.random(OBSTACLE_TALL_MIN_H, OBSTACLE_TALL_MAX_H);

        boolean tall = h >= OBSTACLE_TALL_MIN_H; //Неперепрыгиваемая стена
        boolean toFloor = app.random(1) < 0.5; //Крепим стену к полу или к потолку

        float y = toFloor
            ? FLOOR_Y - h / 2 //Стена стоит на полу
            : CEILING_Y + h / 2; //Стена свисает с потолка

        float x = app.logicalWidth() + SPAWN_OFFSET_X;

        obstacles.add(new Obstacle(app, x, y, OBSTACLE_WIDTH, h, runState, assets.getObstacleFrames()));

        if (tall) { //С неперепрыгиваемой стеной всегда идёт гравитационная сфера
            float sx = x + app.random(-SPHERE_X_RADIUS, SPHERE_X_RADIUS); //Разброс сферы только по X
            float sy = toFloor ? CEILING_Y - SPHERE_OFFSET : FLOOR_Y + SPHERE_OFFSET; //Сфера строго под полом или над потолком, вне поля забега

            entities.add(new GravitySphere(app, sx, sy, runState, assets.getGravitySphereSprite()));
        }
    }

    /** Создаёт снаряд из заданной точки в направлении цели и ставит его в очередь мира. */
    public void fireBullet(float x, float y, float targetX, float targetY, float speed, BulletOwner owner) {
        float dx = targetX - x;
        float dy = targetY - y;
        float len = max(dist(x, y, targetX, targetY), MIN_BULLET_TARGET_DISTANCE);

        PImage sprite = (owner == BulletOwner.PLAYER)
            ? assets.getPlayerBulletSprite()
            : assets.getEnemyBulletSprite();

        addBullet(new Bullet(app, x, y, dx / len * speed, dy / len * speed, owner, sprite));
    }

    /** Выпускает обычную пулю или веер из трёх пуль при активном усилении. */
    public void firePlayerShot(float targetX, float targetY) {
        if (playerShotCooldown > 0) return;
        playerShotCooldown = PLAYER_SHOT_INTERVAL / player.getFireRateMultiplier();

        float dx = targetX - player.getX();
        float dy = targetY - player.getY();
        float angle = (float)Math.atan2(dy, dx);
        float speed = PLAYER_BULLET_SPEED;
        fireBullet(player.getX(), player.getY(), player.getX() + (float)Math.cos(angle) * 100,
            player.getY() + (float)Math.sin(angle) * 100, speed, BulletOwner.PLAYER);
        if (player.hasTripleShot()) {
            float spread = 0.18f;
            for (int sign = -1; sign <= 1; sign += 2) {
                float a = angle + spread * sign;
                fireBullet(player.getX(), player.getY(), player.getX() + (float)Math.cos(a) * 100,
                    player.getY() + (float)Math.sin(a) * 100, speed, BulletOwner.PLAYER);
            }
        }
    }

    /** Добавляет снаряд через очередь, чтобы не менять список сущностей во время обхода. */
    public void addBullet(Bullet b) { //Безопасное добавление: сущность копится в очереди и попадает в entities после обхода (CME-защита)
        pendingEntities.add(b);
    }

    private void addExplosion(Explosion e) { //То же для взрывов, созданных при обработке попаданий
        pendingEntities.add(e);
    }

    /** Переносит отложенные сущности после обхода списка, предотвращая ConcurrentModificationException. */
    private void flushPendingEntities() { //Перенос отложенных сущностей в общий список — вызывается вне циклов обхода entities
        if (pendingEntities.isEmpty()) return;

        entities.addAll(pendingEntities);
        pendingEntities.clear();
    }

    private void onEnemyKilled(Enemy e) { //Единый контракт убийства врага: взрыв + звук + счёт. Вызывать после takeDamage при переходе в DYING
        addExplosion(new Explosion(app, e.getX(), e.getY(), assets.getExplosionFrames())); //Взрыв через очередь: entities нельзя менять во время обхода
        audio.playExplosion();
        runState.registerKill();
    }

    /** Обновляет снаряды отдельно от общего цикла сущностей, чтобы безопасно удалять попадания. */
    private void updateBullets() { //Движение пуль и проверка попаданий
        for (int i = entities.size() - 1; i >= 0; i--) {
            Entity e = entities.get(i);

            if (!(e instanceof Bullet)) continue;

            Bullet b = (Bullet) e;

            if (b.isRemovalReady() || b.isOffScreen()) {
                b.despawn();
                continue;
            }

            if (b.owner == BulletOwner.PLAYER) { //Пуля игрока: первый задетый дрон (труп не считается)
                for (Entity t : entities) {
                    if (!(t instanceof Enemy) || !t.participatesInWorld()) continue;

                    if (dist(b.getX(), b.getY(), t.getX(), t.getY()) <= t.getRadius() + b.getRadius()) {
                        Enemy enemy = (Enemy) t;
                        enemy.takeDamage(1);

                        if (!enemy.participatesInWorld()) onEnemyKilled(enemy);

                        b.despawn();
                        break;
                    }
                }
            } else { //Пуля врага: попадание по игроку
                if (dist(b.getX(), b.getY(), player.getX(), player.getY()) <= b.getRadius() + 14) {
                    if (player.takeDamage(1)) runState.onPlayerDamaged();
                    b.despawn();
                }
            }
        }
    }

    /** Проверяет столкновения игрока с препятствиями и противниками. */
    public void checkPlayerCollisions() {
        if (player.isImmune()) return;

        for (Obstacle obstacle : obstacles) {
            if (!obstacle.overlaps(player)) continue;

            if (player.takeDamage(1)) {
                runState.onPlayerDamaged();
                player.hitObstacle();
            }
            return;
        }

        for (Entity entity : entities) {
            if (!(entity instanceof ElectricalOrb) || !entity.participatesInWorld()) continue;
            ElectricalOrb orb = (ElectricalOrb) entity;
            if (!orb.overlaps(player)) continue;
            if (player.takeDamage(1)) runState.onPlayerDamaged();
            orb.despawn();
            return;
        }

        for (Entity entity : entities) {
            if (!(entity instanceof Enemy) || !entity.participatesInWorld()) continue;

            if (dist(player.getX(), player.getY(), entity.getX(), entity.getY())
                <= entity.getRadius() + ENEMY_CONTACT_RADIUS) {
                if (player.takeDamage(ENEMY_CONTACT_DAMAGE)) {
                    runState.onPlayerDamaged();
                    return;
                }
            }
        }
    }

    /** Использует ближайшую к точке гравитационную сферу, если она там есть. */
    public boolean useGravitySphereAt(float x, float y) {
        for (Entity entity : entities) {
            if (!(entity instanceof GravitySphere) || !entity.participatesInWorld()) continue;
            if (dist(x, y, entity.getX(), entity.getY()) > entity.getRadius() + 8) continue;

            ((GravitySphere) entity).use();
            player.flipGravity();
            return true;
        }

        return false;
    }

    /** Кэширует вертикальный градиент фона в логическом разрешении. */
    private void buildGradient() {
        int w = (int) app.logicalWidth();
        int h = (int) app.logicalHeight();
        bgGradient = app.createImage(w, h, PConstants.RGB);
        bgGradient.loadPixels();

        for (int y = 0; y < h; y++) {
            float t = (float) y / (h - 1);
            int r = (int) PApplet.lerp(10, 28, t);
            int g = (int) PApplet.lerp(14, 18, t);
            int b = (int) PApplet.lerp(28, 44, t);
            int c = (r << 16) | (g << 8) | b;

            for (int x = 0; x < w; x++) {
                bgGradient.pixels[y * w + x] = c;
            }
        }
        bgGradient.updatePixels();
    }

    /** Отрисовывает фон, декорации, препятствия и геометрию игрового поля. */
    public void draw() {
        boolean secondLocation = runState.isSecondLocation();

        // 1. Фон — градиент
        if (bgGradient != null) {
            app.imageMode(PConstants.CORNER);
            app.image(bgGradient, 0, 0);
        } else {
            app.background(12, 16, 24);
        }
        app.noStroke();
        if (secondLocation) {
            app.fill(24, 12, 34, 115);
            app.rect(app.logicalWidth() / 2, app.logicalHeight() / 2,
                app.logicalWidth(), app.logicalHeight());
        }

        // 2. Звёзды (под потолком, полом, пропами, стенами)
        for (Star s : stars) {
            app.noStroke();
            app.fill(s.brightness, s.brightness, s.brightness, s.brightness);
            app.circle(s.x, s.y, s.size);
        }

        // 3. Потолок и пол
        app.noStroke();
        app.fill(secondLocation ? app.color(48, 35, 60) : app.color(35, 43, 55));
        app.rect(app.logicalWidth() / 2, CEILING_Y / 2,
                 app.logicalWidth(), CEILING_Y);
        app.rect(app.logicalWidth() / 2,
                 (FLOOR_Y + app.logicalHeight()) / 2,
                 app.logicalWidth(),
                 app.logicalHeight() - FLOOR_Y);

        // 4. Декорации
        for (Prop p : props) {
            p.render();
        }

        // 5. Стены
        for (Obstacle o : obstacles) {
            o.render();
        }

        // 6. Линии пола и потолка
        app.stroke(secondLocation ? app.color(220, 125, 255) : app.color(100, 180, 220));
        app.strokeWeight(4);
        app.line(0, CEILING_Y, app.logicalWidth(), CEILING_Y);
        app.line(0, FLOOR_Y, app.logicalWidth(), FLOOR_Y);
        app.noStroke();

        if (secondLocation) {
            app.fill(220, 155, 255, 180);
            app.textAlign(PConstants.RIGHT, PConstants.TOP);
            app.textSize(18);
            app.text("SECTOR 02", app.logicalWidth() - 28, FLOOR_Y + 24);
        }
    }

    /** Отрисовывает активные сущности и подбираемые усиления поверх окружения. */
    public void renderEntities() { //Отдельный слой сущностей, рисуется поверх всего остального
        for (Entity e : entities) {
            if (e.isRemovalReady()) continue;
            e.render();
        }
        for (BuffPickup pickup : pickups) pickup.render();
    }
}
