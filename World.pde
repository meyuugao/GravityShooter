class World {
    final float SPAWN_MIN_INTERVAL = 5; //Минимальная пауза между спавнами
    final float SPAWN_MAX_INTERVAL = 8; //Максимальная пауза между спавнами

    final float SPAWN_OFFSET_X = 40; //Спавн за правым краем экрана
    final float SPAWN_MARGIN_Y = 60; //Отступ спавна от пола и потолка

    ArrayList<Entity> entities; //Все живые сущности мира

    float spawnTimer; //Таймер до следующего спавна


    World() {
        entities = new ArrayList<Entity>();

        spawnTimer = random(SPAWN_MIN_INTERVAL, SPAWN_MAX_INTERVAL);

        spawnDrone(); //Первый дрон сразу, для проверки взаимодействия
    }

    void update(float deltaTime) { //Логика мира: спавн, обновление и очистка сущностей
        spawnTimer -= deltaTime;

        if (spawnTimer <= 0) { //Пора заспавнить нового дрона
            spawnDrone();

            spawnTimer = random(SPAWN_MIN_INTERVAL, SPAWN_MAX_INTERVAL);
        }

        for (Entity e : entities) {
            e.update(deltaTime); //Обновляем каждую сущность с фиксированным шагом
        }

        for (int i = entities.size() - 1; i >= 0; i--) { //Удаляем мёртвых с конца списка
            if (entities.get(i).isDead()) entities.remove(i);
        }
    }

    void spawnDrone() { //Создание дрона за правым краем экрана
        float x = width + SPAWN_OFFSET_X;
        float y = random(CEILING_Y + SPAWN_MARGIN_Y, FLOOR_Y - SPAWN_MARGIN_Y);

        entities.add(new Drone(x, y));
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

    void draw() { //Отрисовка геометрии мира
        noStroke();
        fill(35, 43, 55);

        rect(width / 2, CEILING_Y / 2, width, CEILING_Y);
        rect(width / 2, (FLOOR_Y + height) / 2, width, height - FLOOR_Y);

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
