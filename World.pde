class World {
    final float SPAWN_MIN_INTERVAL = 5; //Минимальная пауза между спавнами
    final float SPAWN_MAX_INTERVAL = 8; //Максимальная пауза между спавнами

    final float SPAWN_OFFSET_X = 40; //Спавн за правым краем экрана
    final float SPAWN_MARGIN_Y = 60; //Отступ спавна от пола и потолка

    final float OBSTACLE_MIN_INTERVAL = 2; //Минимальная пауза между препятствиями
    final float OBSTACLE_MAX_INTERVAL = 4; //Максимальная пауза между препятствиями
    final float OBSTACLE_MIN_WIDTH = 26; //Минимальная толщина стены
    final float OBSTACLE_MAX_WIDTH = 44; //Максимальная толщина стены
    final float OBSTACLE_MIN_HEIGHT = 110; //Минимальная высота стены
    final float OBSTACLE_MAX_HEIGHT = 220; //Максимальная высота стены
    final float OBSTACLE_MIN_GAP = 60; //Минимальный зазор между стеной и краями коридора
    final float SPHERE_CHANCE = 0.7; //Шанс появления сферы вместе со стеной
    final float SPHERE_MARGIN_Y = 80; //Отступ сферы от пола и потолка
    final float SPHERE_CLEARANCE_X = 90; //Сфера не прилипает к стене

    ArrayList<Entity> entities; //Все живые сущности мира
    ArrayList<Obstacle> obstacles; //Все активные стены

    float spawnTimer; //Таймер до следующего спавна
    float obstacleTimer; //Таймер до следующего препятствия


    World() {
        entities = new ArrayList<Entity>();
        obstacles = new ArrayList<Obstacle>();

        spawnTimer = random(SPAWN_MIN_INTERVAL, SPAWN_MAX_INTERVAL);
        obstacleTimer = random(OBSTACLE_MIN_INTERVAL, OBSTACLE_MAX_INTERVAL);

        spawnDrone(); //Первый дрон сразу, для проверки взаимодействия
    }

    void update(float deltaTime) { //Логика мира: спавн, обновление и очистка сущностей
        spawnTimer -= deltaTime;

        if (spawnTimer <= 0) { //Пора заспавнить нового дрона
            spawnDrone();

            spawnTimer = random(SPAWN_MIN_INTERVAL, SPAWN_MAX_INTERVAL);
        }

        obstacleTimer -= deltaTime;

        if (obstacleTimer <= 0) { //Пора сгенерировать новую стену
            spawnObstacle();

            obstacleTimer = random(OBSTACLE_MIN_INTERVAL, OBSTACLE_MAX_INTERVAL);
        }

        for (Entity e : entities) {
            e.update(deltaTime); //Обновляем каждую сущность с фиксированным шагом
        }

        for (int i = entities.size() - 1; i >= 0; i--) { //Удаляем мёртвых с конца списка
            if (entities.get(i).isDead()) entities.remove(i);
        }

        for (Obstacle o : obstacles) {
            o.update(deltaTime); //Стены едут влево вместе с миром
        }

        for (int i = obstacles.size() - 1; i >= 0; i--) { //Удаляем уехавшие стены
            if (obstacles.get(i).isOffScreen()) obstacles.remove(i);
        }
    }

    void spawnDrone() { //Создание дрона за правым краем экрана
        float x = width + SPAWN_OFFSET_X;
        float y = random(CEILING_Y + SPAWN_MARGIN_Y, FLOOR_Y - SPAWN_MARGIN_Y);

        entities.add(new Drone(x, y));
    }

    void spawnObstacle() { //Процедурная генерация стены и, возможно, сферы рядом
        float w = random(OBSTACLE_MIN_WIDTH, OBSTACLE_MAX_WIDTH);
        float h = random(OBSTACLE_MIN_HEIGHT, OBSTACLE_MAX_HEIGHT);

        float y = random(CEILING_Y + OBSTACLE_MIN_GAP + h / 2, FLOOR_Y - OBSTACLE_MIN_GAP - h / 2); //Стена крепится к полу или потолку со случайным вылетом
        float x = width + SPAWN_OFFSET_X;

        obstacles.add(new Obstacle(x, y, w, h));

        if (random(1) < SPHERE_CHANCE) { //Сфера появляется вместе со стеной случайно
            float sx = x + random(-SPHERE_CLEARANCE_X, SPHERE_CLEARANCE_X);
            float sy = random(CEILING_Y + SPHERE_MARGIN_Y, FLOOR_Y - SPHERE_MARGIN_Y);

            entities.add(new GravitySphere(sx, sy));
        }
    }

    boolean shootAt(float x, float y) { //Костыль для проверки взаимодействия, убивает первого задетого
        for (Entity e : entities) {
            if (e.isDead()) continue;

            if (dist(x, y, e.x, e.y) <= e.radius + 8) {
                e.takeDamage(e.hp);
                return true;
            }
        }

        return false;
    }

    Obstacle obstacleAt(float x, float y) { //Поиск стены под точкой, для кликов
        for (Obstacle o : obstacles) {
            if (abs(x - o.x) <= o.w / 2 && abs(y - o.y) <= o.h / 2) {
                return o;
            }
        }

        return null;
    }

    ArrayList<Entity> getEntities() { //Список сущностей для проверки кликов
        return entities;
    }

    ArrayList<Obstacle> getObstacles() { //Список стен для проверки столкновений
        return obstacles;
    }

    void draw() { //Отрисовка геометрии мира
        noStroke();
        fill(35, 43, 55);

        rect(width / 2, CEILING_Y / 2, width, CEILING_Y);
        rect(width / 2, (FLOOR_Y + height) / 2, width, height - FLOOR_Y);

        for (Obstacle o : obstacles) {
            o.render(); //Стены рисуются между фоном и сущностями
        }

        stroke(100, 180, 220);
        strokeWeight(4);

        line(0, CEILING_Y, width, CEILING_Y);
        line(0, FLOOR_Y, width, FLOOR_Y);
    }

    void renderEntities() { //Отдельный слой сущностей, рисуется поверх всего остального
        for (Entity e : entities) {
            if (e.isDead()) continue;

            e.render();
        }
    }
}
