class Drone extends Entity {
    final float MIN_DRIFT_SPEED = 160; //Минимальная скорость подлёта справа
    final float MAX_DRIFT_SPEED = 280; //Максимальная скорость подлёта справа
    final float WOBBLE_MAX = 100; //Размах рысканья влево-вправо в зоне кружения
    final float MIN_ANCHOR_RADIUS = 100; //Минимальный горизонтальный радиус кружения над игроком
    final float MAX_ANCHOR_RADIUS = 180; //Максимальный горизонтальный радиус кружения над игроком
    final float SCREEN_LEFT_LIMIT = 80; //Ближайшая к левому краю позиция дрона
    final float HOVER_FOLLOW_SPEED = 3.0f; //Скорость слежения дрона за высотой игрока

    float driftSpeed; //Скорость подлёта вместе с миром
    float anchorRadius; //Персональный горизонтальный радиус кружения
    float hoverGap; //На сколько дрон держится выше игрока относительно гравитации
    float baseY; //Средняя высота, вокруг неё покачивание
    float bobAmplitude; //Амплитуда покачивания по вертикали
    float bobSpeed; //Скорость фазы покачивания
    float bobPhase; //Текущая фаза покачивания

    float turnTimer; //Таймер до перегенерации параметров движения


    Drone(float x, float y) {
        super(x, y, 12, 3);

        driftSpeed = random(MIN_DRIFT_SPEED, MAX_DRIFT_SPEED);
        anchorRadius = random(MIN_ANCHOR_RADIUS, MAX_ANCHOR_RADIUS);
        hoverGap = random(40, 90); //Дистанция зависания над игроком

        baseY = y;
        bobPhase = random(TWO_PI);

        randomizeMovement();

        turnTimer = random(0.8, 2.5);
    }

    void randomizeMovement() { //Разовая перегенерация параметров движения
        vx = random(-WOBBLE_MAX, WOBBLE_MAX);
        bobAmplitude = random(10, 24);
        bobSpeed = random(2.5, 6.0);
    }

    void update(float deltaTime) {
        turnTimer -= deltaTime;

        if (turnTimer <= 0) { //Периодически освежаем характер движения
            randomizeMovement();
            turnTimer = random(0.8, 2.5);
        }

        float leftBound = max(player.x - anchorRadius, SCREEN_LEFT_LIMIT); //Границы зоны кружения над игроком
        float rightBound = player.x + anchorRadius;

        if (x > rightBound) {
            x -= driftSpeed * deltaTime; //Подлетаем справа вместе с миром
        } else {
            x += vx * deltaTime; //Рысканье внутри зоны кружения

            if (x < leftBound) { //Не даём выйти из зоны влево
                x = leftBound;
                vx = abs(vx);
            }

            if (x > rightBound) { //Не даём выйти из зоны вправо
                x = rightBound;
                vx = -abs(vx);
            }
        }

        bobPhase += bobSpeed * deltaTime;
        y = baseY + sin(bobPhase) * bobAmplitude; //Покачивание вверх-вниз

        float targetY = player.y - gravityDirectionSide() * hoverGap; //Цель по вертикали: над или под игроком относительно гравитации
        baseY += (targetY - baseY) * min(HOVER_FOLLOW_SPEED * deltaTime, 1.0f); //Плавно тянем высоту дрона к игроку

        baseY = constrain(baseY, CEILING_Y + 30, FLOOR_Y - 30); //Дрон не прижимается к линиям пола и потолка
    }

    float gravityDirectionSide() { //Знак стороны зависания: при обычной гравитации дрон сверху, при перевёрнутой снизу
        return player.gravityDirection == Direction.DOWN ? 1 : -1;
    }

    void render() {
        noStroke();
        fill(255, 90, 90);

        ellipse(x, y, radius * 2, radius * 2); //Маленький кружок дрона
    }
}
