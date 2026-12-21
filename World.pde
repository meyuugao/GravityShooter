/** Состояние и симуляция игрового мира: сущности, препятствия, декорации и отложенное добавление объектов. */
class World {
    // Константы геометрии и игровой логики
    public static final float CEILING_Y = 100; // Координата линии потолка, пиксели.
    public static final float FLOOR_Y = 500; // Координата линии пола, пиксели.
    private static final int DRONE_CONTACT_DAMAGE = 1; // Урон игроку при касании дрона, единицы здоровья.
    private static final float DRONE_CONTACT_RADIUS = 24.0f; // Дополнительный радиус проверки касания дрона, пиксели.
    private static final float PLAYER_BULLET_SPEED = 900; // Скорость снаряда игрока, пиксели/с.
    private static final float MIN_BULLET_TARGET_DISTANCE = 1.0f; // Минимальная длина вектора при расчёте направления снаряда, пиксели.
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
    private final ArrayList<Star> stars = new ArrayList<>();
    private static final int STAR_COUNT = 80;
    private PImage bgGradient;   // Кэшированный градиент.

    // Внешние зависимости
    private final PApplet app; // Контекст Processing для генерации, симуляции и отрисовки мира.
    private final Player player; // Игрок, участвующий в столкновениях и получающий эффекты мира.
    private final RunState runState; // Состояние забега, задающее скорость и сложность.
    private final Audio audio; // Аудиосистема для звуков игровых событий.
    private final GameAssets assets; // Загруженные изображения и кадры анимаций.

    // Внутренние коллекции объектов мира
    private final ArrayList<Prop> props = new ArrayList<>(); // Декоративные объекты фонового слоя.
    private final ArrayList<Entity> entities; // Активные игровые сущности.
    private final ArrayList<Entity> pendingEntities; // Очередь добавления сущностей после обхода основного списка.
    private final ArrayList<Obstacle> obstacles; // Активные препятствия.

    // Внутренние таймеры генерации
    private float propTimer; // Время до появления следующей декорации, с.
    private float spawnTimer; // Время до появления следующего дрона, с.
    private float obstacleTimer; // Время до появления следующего препятствия, с.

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

        float x = ((GravityShooter) app).logicalWidth() + w;

        // ▶ flipY = true для потолка
        props.add(new Prop(app, x, y, sprite, w, h, parallax, !toFloor, isFar, runState));
    }

    public World(PApplet app, Player player, RunState runState, Audio audio, GameAssets assets) {
        this.app = app;
        this.player = player;
        this.runState = runState;
        this.audio = audio;
        this.assets = assets;
        entities = new ArrayList<Entity>();
        pendingEntities = new ArrayList<Entity>();
        obstacles = new ArrayList<Obstacle>();

        spawnTimer = app.random(SPAWN_MIN_INTERVAL, SPAWN_MAX_INTERVAL);
        obstacleTimer = app.random(OBSTACLE_MIN_INTERVAL, OBSTACLE_MAX_INTERVAL);
        propTimer = app.random(PROP_MIN_INTERVAL, PROP_MAX_INTERVAL);
        
        for (int i = 0; i < STAR_COUNT; i++) {
        stars.add(new Star(app, ((GravityShooter) app).logicalWidth(), ((GravityShooter) app).logicalHeight()));
        }

        spawnDrone();
        spawnProp();   // одна декорация сразу
        spawnProp();   // и ещё одну — чтобы сцена не была пустой на старте
        buildGradient();
    }

    public void update(float deltaTime) { //Логика мира: спавн, обновление и очистка сущностей
        spawnTimer -= deltaTime;

        if (spawnTimer <= 0) { //Пора заспавнить нового дрона
            spawnDrone();

            spawnTimer = app.random(SPAWN_MIN_INTERVAL, SPAWN_MAX_INTERVAL);
        }

        obstacleTimer -= deltaTime;

        if (obstacleTimer <= 0) { //Пора сгенерировать новую стену
            spawnObstacle();

            obstacleTimer = app.random(OBSTACLE_MIN_INTERVAL, OBSTACLE_MAX_INTERVAL);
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
        float lw = ((GravityShooter) app).logicalWidth();
        float lh = ((GravityShooter) app).logicalHeight();

        for (Star s : stars) {
        s.x -= s.speed * deltaTime;
        if (s.x < -5) {
        s.x = lw + 5;              
        s.y = app.random(lh);      
    }
}
    }

    private void spawnDrone() { //Создание дрона за правым краем экрана
        float x = ((GravityShooter) app).logicalWidth() + SPAWN_OFFSET_X;
        float y = app.random(CEILING_Y + SPAWN_MARGIN_Y, FLOOR_Y - SPAWN_MARGIN_Y);

        entities.add(new Drone(app, x, y, player, runState, this, assets.getDroneFrames(), assets.getDroneDeathFrames()));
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

        float x = ((GravityShooter) app).logicalWidth() + SPAWN_OFFSET_X;

        obstacles.add(new Obstacle(app, x, y, OBSTACLE_WIDTH, h, runState, assets.getObstacleFrames()));

        if (tall) { //С неперепрыгиваемой стеной всегда идёт гравитационная сфера
            float sx = x + app.random(-SPHERE_X_RADIUS, SPHERE_X_RADIUS); //Разброс сферы только по X
            float sy = toFloor ? CEILING_Y - SPHERE_OFFSET : FLOOR_Y + SPHERE_OFFSET; //Сфера строго под полом или над потолком, вне поля забега

            entities.add(new GravitySphere(app, sx, sy, runState, assets.getGravitySphereSprite()));
        }
    }

    /** Создаёт снаряд из заданной точки в направлении цели и ставит его в очередь мира. */
   public void fireBullet(float x, float y, float targetX, float targetY,
                       float speed, BulletOwner owner) {
    float dx = targetX - x;
    float dy = targetY - y;
    float len = max(dist(x, y, targetX, targetY), MIN_BULLET_TARGET_DISTANCE);

    //Выбираем спрайт по владельцу пули
    PImage sprite = (owner == BulletOwner.PLAYER)
        ? assets.getPlayerBulletSprite()
        : assets.getEnemyBulletSprite();

    addBullet(new Bullet(app, x, y, dx / len * speed, dy / len * speed, owner, sprite));
}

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

    private void onEnemyKilled(Entity e) { //Единый контракт убийства врага: взрыв + звук + счёт. Вызывать после takeDamage при переходе в DYING
        addExplosion(new Explosion(app, e.x, e.y, assets.getExplosionFrames())); //Взрыв через очередь: entities нельзя менять во время обхода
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
                    if (!(t instanceof Drone) || !t.participatesInWorld()) continue;

                    if (dist(b.x, b.y, t.x, t.y) <= t.radius + b.radius) {
                        t.takeDamage(1);

                        if (!t.participatesInWorld()) onEnemyKilled(t);

                        b.despawn();
                        break;
                    }
                }
            } else { //Пуля врага: попадание по игроку
                if (dist(b.x, b.y, player.getX(), player.getY()) <= b.radius + 14) {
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
            if (!(entity instanceof Drone) || !entity.participatesInWorld()) continue;

            if (dist(player.getX(), player.getY(), entity.x, entity.y)
                <= entity.radius + World.DRONE_CONTACT_RADIUS) {
                if (player.takeDamage(DRONE_CONTACT_DAMAGE)) {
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
            if (dist(x, y, entity.x, entity.y) > entity.radius + 8) continue;

            ((GravitySphere) entity).use();
            player.flipGravity();
            return true;
        }

        return false;
    }
    private void buildGradient() {
    int w = (int) ((GravityShooter) app).logicalWidth();
    int h = (int) ((GravityShooter) app).logicalHeight();
    bgGradient = app.createImage(w, h, PConstants.RGB);
    bgGradient.loadPixels();

    for (int y = 0; y < h; y++) {
        float t = (float) y / (h - 1);
        // Верх: тёмно-синий (10, 14, 28), низ: тёмно-фиолетовый (28, 18, 44)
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

    public void draw() {
        if (bgGradient != null) {
        app.imageMode(PConstants.CORNER);
        app.image(bgGradient, 0, 0);
        }
        for (Star s : stars) {
        app.noStroke();
        app.fill(s.brightness, s.brightness, s.brightness, s.brightness);
        app.circle(s.x, s.y, s.size);
        }
        //Отрисовка геометрии мира
        app.noStroke();
        app.fill(35, 43, 55);

        app.rect(((GravityShooter) app).logicalWidth() / 2, CEILING_Y / 2, ((GravityShooter) app).logicalWidth(), CEILING_Y);
        app.rect(((GravityShooter) app).logicalWidth() / 2, (FLOOR_Y + ((GravityShooter) app).logicalHeight()) / 2, ((GravityShooter) app).logicalWidth(), ((GravityShooter) app).logicalHeight() - FLOOR_Y);

        for (Prop p : props) {
            p.render();
        }

        for (Star s : stars) {
        app.noStroke();
        app.fill(s.brightness, s.brightness, s.brightness, s.brightness);
        app.circle(s.x, s.y, s.size);
        }

        for (Obstacle o : obstacles) {
            o.render(); //Стены рисуются между фоном и сущностями
        }

        app.stroke(100, 180, 220);
        app.strokeWeight(4);

        app.line(0, CEILING_Y, ((GravityShooter) app).logicalWidth(), CEILING_Y);
        app.line(0, FLOOR_Y, ((GravityShooter) app).logicalWidth(), FLOOR_Y);
    }

    public void renderEntities() { //Отдельный слой сущностей, рисуется поверх всего остального
        for (Entity e : entities) {
            if (e.isRemovalReady()) continue;

            e.render();
        }
    }
}
