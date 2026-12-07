final float CEILING_Y = 100;
final float FLOOR_Y = 500;

final float GRAVITY = 1800;
final float JUMP_SPEED = 650;

Player player;
World world;
Hud hud;

boolean jumpKeyHeld = false;

int previousFrameMillis;

final float PHYSICS_DT = 1.0f / 60.0f;
final int MAX_PHYSICS_STEPS_PER_FRAME = 5;

float accumulator = 0;

void settings() {
    size(1000, 650); //Установка размера окна
}

void setup() {
    frameRate(180); //Установка максимальной частоты кадров

    rectMode(CENTER); //Координаты RECT - центер, а не угол
    textAlign(LEFT, TOP); //Текст автоматически прилегает к левому верхнему углу и интерпретирует координаты как offset от левого угла

    player = new Player(180, FLOOR_Y - 32); //Создание нового экземпляра Player
    world = new World();
    hud = new Hud();

    previousFrameMillis = millis(); //Запись времени начала отрисовки первого кадра
}

void draw() {
    int currentTime = millis(); //Сохраняем текущее время начала отрисовки кадра для рассчёта frameTime
    float frameTime = (currentTime - previousFrameMillis) / 1000.0f; //Рассчёт времени на кадр

    previousFrameMillis = currentTime; //Обновляем время начала отрисовки предыдущего кадра на текущий

    accumulator = min(
        accumulator + frameTime, //Добавляем прошеднее время в аккумулятор
        PHYSICS_DT * MAX_PHYSICS_STEPS_PER_FRAME //Ограничиваем накопленное время
    );

    while (accumulator >= PHYSICS_DT) { //Проверяем накопилось ли время для обновления физики
        player.update(PHYSICS_DT); //Обновляем физику с фиксированным временным шагом
        accumulator -= PHYSICS_DT; //Вычитаем обработанное время из аккумулятора
    }

    background(12, 16, 24); //Заливаем бекграунд

    world.draw(); //Отрисовка мира
    player.render(); //Рендер игрока
    hud.draw(); //Отрисовка худа
}

void keyPressed() {
    if (isJumpKey() && !jumpKeyHeld) {
        player.jump();
        jumpKeyHeld = true;
    }

    if (isCrouchKey()) {
        player.crouchKeyPressed();
    }
}

void keyReleased() {
    if (isJumpKey()) {
        jumpKeyHeld = false;
    }
}

boolean isJumpKey() {
    return key == 'w' || key == 'W' || key == 'ц' || key == 'Ц' || key == ' ';
}

boolean isCrouchKey() {
    return key == 's' || key == 'S' || key == 'ы' || key == 'Ы';
}

void mousePressed() {
    if (mouseButton == RIGHT) {
        player.flipGravity();
    }
}
