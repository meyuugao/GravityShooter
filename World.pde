/** Состояние и симуляция игрового мира: сущности, препятствия, декорации и отложенное добавление объектов. */
class World {
    // Константы геометрии и игровой логики
    public static final float CEILING_Y = 100; // Координата линии потолка, пиксели.
    public static final float FLOOR_Y = 500; // Координата линии пола, пиксели.
    private static final float ORB_SPAWN_RETRY_INTERVAL = 0.65f;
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
    private final PApplet app; // Контекст Processing для генерации, симуляции и отрисовки мира.
    private final Progression progression;
    private final float logicalWidth;
    private final float logicalHeight;
    private final Player player; // Игрок, участвующий в столкновениях и получающий эффекты мира.
    private final RunState runState; // Состояние забега, задающее скорость и сложность.
    private final GameAssets assets; // Загруженные изображения и кадры анимаций.
    private final WorldSpawner spawner; // Генерация сущностей, препятствий и декораций.
    private final CollisionSystem collisionSystem; // Проверка столкновений игрока с объектами мира.
    private final CombatSystem combatSystem; // Боевая логика и обработка снарядов.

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
    private boolean advancedContentActive;

    public World(PApplet app, Player player, RunState runState, Audio audio, GameAssets assets,
                 Progression progression, float logicalWidth, float logicalHeight) {
        this.app = app;
        this.player = player;
        this.runState = runState;
        this.assets = assets;
        this.progression = progression;
        this.logicalWidth = logicalWidth;
        this.logicalHeight = logicalHeight;
        spawner = new WorldSpawner(app, this, player, runState, assets, logicalWidth, logicalHeight,
            entities, obstacles, props, stars, pickups);
        collisionSystem = new CollisionSystem(app, player, runState, entities, obstacles);
        combatSystem = new CombatSystem(app, player, runState, audio, assets,
            entities, pendingEntities);

        spawnTimer = SPAWN_MIN_INTERVAL;
        obstacleTimer = OBSTACLE_MIN_INTERVAL;
        propTimer = PROP_MIN_INTERVAL;
        pickupTimer = 12.0f;
    }

    /** Начинает генерацию объектов после экрана ожидания старта. */
    public void beginRun() {
        extracting = false;
        spawnTimer = spawner.nextEnemyInterval(false);
        obstacleTimer = app.random(OBSTACLE_MIN_INTERVAL, OBSTACLE_MAX_INTERVAL);
        propTimer = app.random(PROP_MIN_INTERVAL, PROP_MAX_INTERVAL);
        spawner.spawnStars();
        buildGradient();
        pickupTimer = app.random(10.0f, 15.0f);
        advancedContentActive = runState.hasAdvancedContent();
        orbTimer = advancedContentActive ? spawner.nextOrbInterval() : Float.MAX_VALUE;
        spawner.spawnDrone();
        if (runState.getMode() == GameMode.ENDLESS) spawner.spawnRammingDrone();
        spawner.spawnProp();
        spawner.spawnProp();
    }

    /** Обновляет таймеры, спавн, сущности, столкновения и объекты игрового мира. */
    public void update(float deltaTime) {
        combatSystem.update(deltaTime);
        if (extracting) return;
        spawnTimer -= deltaTime;

        if (spawnTimer <= 0) {
            float rammingChance = runState.hasAdvancedContent()
                ? (runState.isSecondLocation() ? min(WorldSpawner.RAMMING_DRONE_CHANCE + 0.15f, 0.65f) : WorldSpawner.RAMMING_DRONE_CHANCE)
                : 0.0f;
            boolean ramming = app.random(1) < rammingChance;
            if (ramming) spawner.spawnRammingDrone();
            else spawner.spawnDrone();
            spawnTimer = spawner.nextEnemyInterval(ramming);
        }

        if (runState.hasAdvancedContent() && !advancedContentActive) {
            advancedContentActive = true;
            spawnTimer = spawner.nextEnemyInterval(false);
            orbTimer = spawner.nextOrbInterval();
        }

        // Стены создаются раньше шаров, чтобы проверка учитывала и спавн на этом шаге.
        obstacleTimer -= deltaTime;
        if (obstacleTimer <= 0) {
            spawner.spawnObstacle();
            obstacleTimer = app.random(OBSTACLE_MIN_INTERVAL, OBSTACLE_MAX_INTERVAL);
        }

        if (advancedContentActive) {
            orbTimer -= deltaTime;
            if (orbTimer <= 0) {
                orbTimer = spawner.spawnElectricalOrb()
                    ? spawner.nextOrbInterval()
                    : ORB_SPAWN_RETRY_INTERVAL;
            }
        }

        for (Entity e : entities) {
            e.update(deltaTime); //Обновляем каждую сущность с фиксированным шагом
        }

        flushPendingEntities(); //Пули и взрывы, созданные при update, добавляются после обхода (CME-защита)

        combatSystem.updateBullets(); //Пули: попадания и очистка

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
            spawner.spawnProp();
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
        int runs = progression.getCompletedRuns();
        if (runs >= 2) {
            pickupTimer -= dt;
            if (pickupTimer <= 0) {
                spawner.spawnPickup(runs);
                pickupTimer = app.random(12.0f, 18.0f);
            }
        }
        collisionSystem.updatePickups(pickups, dt);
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
        float lw = logicalWidth;
        float lh = logicalHeight;
        for (Star s : stars) {
            s.x -= s.speed * deltaTime;
            if (s.x < -5) { s.x = lw + 5; s.y = app.random(lh); }
        }
    }

    /**
     * Принимает запрос на выстрел от сущности и передаёт его боевой подсистеме.
     * World сохраняет точку входа для противников, но не реализует баллистику.
     */
    public void fireBullet(float x, float y, float targetX, float targetY,
                           float speed, BulletOwner owner) {
        combatSystem.fireBullet(x, y, targetX, targetY, speed, owner);
    }

    /** Проверяет столкновения игрока с объектами игрового мира. */
    public void checkPlayerCollisions() {
        collisionSystem.checkPlayerCollisions();
    }

    /** Активирует гравитационную сферу в указанной точке игрового мира. */
    public void useGravitySphereAt(float x, float y) {
        collisionSystem.useGravitySphereAt(x, y);
    }

    /** Передаёт боевой подсистеме запрос на выстрел игрока. */
    public void firePlayerShot(float targetX, float targetY) {
        combatSystem.firePlayerShot(targetX, targetY);
    }

    /** Переносит отложенные сущности после обхода списка, предотвращая ConcurrentModificationException. */
    private void flushPendingEntities() { //Перенос отложенных сущностей в общий список — вызывается вне циклов обхода entities
        if (pendingEntities.isEmpty()) return;

        entities.addAll(pendingEntities);
        pendingEntities.clear();
    }

    /** Кэширует вертикальный градиент фона в логическом разрешении. */
    private void buildGradient() {
        int w = (int) logicalWidth;
        int h = (int) logicalHeight;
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

    /** Отрисовывает мир и игровые объекты в исходном порядке слоёв. */
    public void render() { render(true); }

    /** Отрисовывает мир; trail отключается для сюжетных переходов. */
    public void render(boolean renderTrail) {
        drawEnvironment();
        if (renderTrail) player.renderTrail();
        player.render();
        for (Entity entity : entities) {
            if (!entity.isRemovalReady()) entity.render();
        }
        for (BuffPickup pickup : pickups) pickup.render();
    }

    /** Отрисовывает фон, декорации, препятствия и геометрию игрового поля. */
    public void draw() { drawEnvironment(); }

    private void drawEnvironment() {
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
            app.rect(logicalWidth / 2, logicalHeight / 2,
                logicalWidth, logicalHeight);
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
        app.rect(logicalWidth / 2, CEILING_Y / 2,
                 logicalWidth, CEILING_Y);
        app.rect(logicalWidth / 2,
                 (FLOOR_Y + logicalHeight) / 2,
                 logicalWidth,
                 logicalHeight - FLOOR_Y);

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
        app.line(0, CEILING_Y, logicalWidth, CEILING_Y);
        app.line(0, FLOOR_Y, logicalWidth, FLOOR_Y);
        app.noStroke();

        if (secondLocation) {
            app.fill(220, 155, 255, 180);
            app.textAlign(PConstants.RIGHT, PConstants.TOP);
            app.textSize(18);
            app.text("SECTOR 02", logicalWidth - 28, FLOOR_Y + 24);
        }
    }

}
