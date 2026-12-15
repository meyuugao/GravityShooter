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

    Animator animator;
    Animator deathAnimator;
    boolean isDying = false;

    Drone(float x, float y) {
        super(x, y, 12, 3);

        driftSpeed = random(MIN_DRIFT_SPEED, MAX_DRIFT_SPEED);
        anchorRadius = random(MIN_ANCHOR_RADIUS, MAX_ANCHOR_RADIUS);
        hoverGap = random(40, 90); //Дистанция зависания над игроком

        baseY = y;
        bobPhase = random(TWO_PI);

        randomizeMovement();
        
        turnTimer = random(0.8, 2.5);
        if (droneFrames != null) {
            animator = new Animator(droneFrames, 100);
        }
        if (droneDeathFrames != null) {
            deathAnimator = new Animator(droneDeathFrames, 80, false);
        }
    }
      @Override
    void takeDamage(int amount) {
        super.takeDamage(amount); // Вызываем базовый метод (уменьшает hp)
        
        // Если здоровье упало до 0 и мы еще не в процессе смерти
        if (!alive && !isDying) {
            isDying = true;
            if (deathAnimator != null) {
                animator = deathAnimator; // Переключаем аниматор
                animator.reset();         // Начинаем с 1-го кадра
            }
        }
    }
     @Override
    boolean isDead() {
        if (isDying) {
            return animator == null || animator.isFinished();
        }
        return false; // Пока isDying == false, он не удаляется
    }

    void randomizeMovement() { //Разовая перегенерация параметров движения
        vx = random(-WOBBLE_MAX, WOBBLE_MAX);
        bobAmplitude = random(10, 24);
        bobSpeed = random(2.5, 6.0);
    }

    void update(float deltaTime) {
        if (animator != null) {
            animator.update();
        }
         if (isDying) {
            y += 150 * deltaTime;
            return;
        }

        turnTimer -= deltaTime;
        if (turnTimer <= 0) { //Периодически освежаем характер движения
            randomizeMovement();
            turnTimer = random(0.8, 2.5);
        }
        
        float leftBound = max(player.x - anchorRadius, SCREEN_LEFT_LIMIT);
        float rightBound = player.x + anchorRadius;

        if (x > rightBound) {
            x -= driftSpeed * deltaTime;
        } else {
            x += vx * deltaTime;
            if (x < leftBound) { x = leftBound; vx = abs(vx); }
            if (x > rightBound) { x = rightBound; vx = -abs(vx); }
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
    
    if (animator != null && animator.getCurrentFrame() != null) {
        pushMatrix();
        translate(x, y);
        imageMode(CENTER);
        
        // Если дрон сейчас умирает, включаем эффект растворения
        if (isDying) {
            float progress = 0;
            // Вычисляем прогресс от 0.0 (начало) до 1.0 (конец)
            if (animator.frames != null && animator.frames.length > 1) {
                progress = (float) animator.frameIndex / (animator.frames.length - 1);
            } else {
                progress = 1.0; // Если кадр всего один, сразу исчезает
            }
            
            // Переводим прогресс в альфа-канал: 255 -> 0
            float alpha = 255 * (1.0 - progress);
            
            // Накладываем прозрачность (Белый цвет, заданная альфа)
            tint(255, alpha); 
        }
        
        image(animator.getCurrentFrame(), 0, 0, radius * 4, radius * 4); 
        
        // ВАЖНО: Сбрасываем прозрачность, чтобы следующие объекты рисовались нормально
        noTint(); 
        
        popMatrix();
    } else {
        // Запасной вариант, если спрайт не загрузился
        fill(255, 90, 90);
        ellipse(x, y, radius * 2, radius * 2);
    }
}
}
