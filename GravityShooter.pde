final float CEILING_Y = 100;
final float FLOOR_Y = 500;

final float GRAVITY = 1800;
final float JUMP_SPEED = 650;

Player player;
World world;
Hud hud;
PImage characterSheet;
PImage[] idleFrames;
PImage[] jumpFrames;
PImage[] crouchFrames;
PImage droneSheet;
PImage[] droneFrames;
PImage droneDeathSheet;
PImage[] droneDeathFrames;
PImage[] explosionFrames;


float worldSpeed;         // Скорость скролла мира (пикс/кадр)
float distance;           // Пройденная дистанция в "метрах"
int score = 0;
int combo = 1;
int lives = 3;
float comboTimer = 0;

boolean gameOver = false;
boolean paused = false;
boolean jumpKeyHeld = false;

int previousFrameMillis;

final float PHYSICS_DT = 1.0f / 60.0f;
final int MAX_PHYSICS_STEPS_PER_FRAME = 5;

float accumulator = 0;

void settings() {
    size(1280, 720); //Установка размера окна
}

void setup() {
    explosionSound = new SoundFile(this, "explosion.wav");   // ← новое
    if (explosionSound == null) {
    println("Не удалось загрузить explosion.wav");
}
    footstepSound = new SoundFile(this, "footsteps.MP3");
    if (footstepSound == null) {
        println("Не удалось загрузить footsteps.wav");
}
  characterSheet = loadImage("AnimationSheet_Character.png"); //загрузка спрайт листа
  idleFrames = new PImage[]{ //анимация бега
     characterSheet.get(0, 100, 25, 30), // кадр 1
     characterSheet.get(32, 100, 25, 30), // кадр 2
     characterSheet.get(64, 100, 25, 30), // кадр 3
     characterSheet.get(96, 100, 25, 30), // кадр 4
     characterSheet.get(128, 100, 25, 30), // кадр 5
     characterSheet.get(160, 100, 25, 30), // кадр 6
     characterSheet.get(192, 100, 25, 30), // кадр 7
     characterSheet.get(224, 100, 25, 30), // кадр 8
  };
   jumpFrames = new PImage[]{ //анимация прыжка
     characterSheet.get(0, 162, 25, 30), // кадр 1
     characterSheet.get(32, 162, 25, 30), // кадр 2
     characterSheet.get(64, 162, 25, 30), // кадр 3
     characterSheet.get(96, 162, 25, 30), // кадр 4
     characterSheet.get(128, 162, 25, 30), // кадр 5
     characterSheet.get(160, 162, 25, 30), // кадр 6
     characterSheet.get(192, 162, 25, 30), // кадр 7
     characterSheet.get(224, 162, 25, 30), // кадр 8
  };
  crouchFrames = new PImage[]{ //анимация присяда
     characterSheet.get(32, 131, 25, 30), // кадр 1
     characterSheet.get(64, 131, 25, 30), // кадр 2
     characterSheet.get(96, 131, 25, 30), // кадр 3
     characterSheet.get(128, 131, 25, 30), // кадр 4
  };
  droneSheet = loadImage("Walk_scan.png"); 
  explosionFrames = new PImage[10];
for (int i = 0; i < 10; i++) {
    explosionFrames[i] = loadImage("Circle_explosion" + (i + 1) + ".png");
}

if (droneSheet != null) {
    int totalFrames = 8;
    int frameW = droneSheet.width / totalFrames; 
    int frameH = droneSheet.height; 
    
    droneFrames = new PImage[totalFrames];
    for (int i = 0; i < totalFrames; i++) {
        droneFrames[i] = droneSheet.get(i * frameW, 0, frameW, frameH);
    }
} else {
    println("ОШИБКА: Не удалось загрузить drone_sheet.png");
}
droneDeathSheet = loadImage("Death.png"); 
if (droneDeathSheet != null) {
    int totalDeathFrames = 6;
    int frameW = droneDeathSheet.width / totalDeathFrames;
    int frameH = droneDeathSheet.height;
    
    droneDeathFrames = new PImage[totalDeathFrames];
    for (int i = 0; i < totalDeathFrames; i++) {
        droneDeathFrames[i] = droneDeathSheet.get(i * frameW, 0, frameW, frameH);
    }
}

    frameRate(180); //Установка максимальной частоты кадров
    
    rectMode(CENTER); //Координаты RECT (точка отсчёта) - центр, а не угол
    textAlign(CENTER, CENTER);

    screen = "menu";
    resetGame();
}

void resetGame() {
    player = new Player(180, FLOOR_Y - 32); //Создание нового экземпляра Player
    world = new World(); //Создание нового экземпляра World
    hud = new Hud(); //Создание нового экземпляра Hud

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

        world.update(PHYSICS_DT); //Обновляем мир и всех сущностей в нём

        accumulator -= PHYSICS_DT; //Вычитаем обработанное время из аккумулятора
    }
    
    background(12, 16, 24); //Заливаем бекграунд

    world.draw(); //Отрисовка мира
    player.renderTrail(); //отрисовка следа
    player.render(); //Рендер игрока
    hud.draw(); //Отрисовка худа
    world.renderEntities(); //Сущности рисуются поверх всех слоёв
    
    // --- Маршрутизация по экранам ---
    if (screen.equals("menu"))     { drawMenu(); return; }
    if (screen.equals("modes"))    { drawModesScreen(); return; }
    if (screen.equals("training")) { drawTrainingScreen(); return; }
    if (screen.equals("shop"))     { drawShopScreen(); return; }
    
    score += (int)(worldSpeed * 0.02); // Начисление очков за дистанцию
    
    // ---- Комбо-таймер ----
    if (comboTimer > 0) { comboTimer--; }
    else { combo = 1; }
    
}

void keyPressed() {
    if (isJumpKey() && !jumpKeyHeld) {
        player.jump();
        jumpKeyHeld = true;
    }

    if (isCrouchKey()) {
        player.crouchKeyPressed();
    }

    if (isLeftKey()) {
        player.moveLeft = true; //Зажали движение влево
    }

    if (isRightKey()) {
        player.moveRight = true; //Зажали движение вправо
    }
}

void keyReleased() {
    if (isJumpKey()) {
        jumpKeyHeld = false;
    }

    if (isLeftKey()) {
        player.moveLeft = false; //Отпустили движение влево
    }

    if (isRightKey()) {
        player.moveRight = false; //Отпустили движение вправо
    }
}

boolean isJumpKey() {
    return key == 'w' || key == 'W' || key == 'ц' || key == 'Ц' || key == ' ';
}

boolean isCrouchKey() {
    return key == 's' || key == 'S' || key == 'ы' || key == 'Ы';
}

boolean isLeftKey() {
    return key == 'a' || key == 'A' || key == 'ф' || key == 'Ф' || (key == CODED && keyCode == LEFT);
}

boolean isRightKey() {
    return key == 'd' || key == 'D' || key == 'в' || key == 'В' || (key == CODED && keyCode == RIGHT);
}

void mousePressed() {
    // --- Экраны меню ---
    if (screen.equals("menu"))     { handleMenuClick(); return; }
    if (screen.equals("modes"))    { handleModesClick(); return; }
    if (screen.equals("training")) { handleTrainingClick(); return; }
    if (screen.equals("shop"))     { handleShopClick(); return; }

    // --- Игровой экран ---
    if (gameOver) {
        if (mouseButton == LEFT) { resetGame(); }  // перезапуск
        if (mouseButton == RIGHT) { resetGame(); screen = "menu"; }
        return;
    }
    
    if (mouseButton == RIGHT) {
        player.flipGravity();
    }

    if (mouseButton == LEFT) {
        if (world.shootAt(mouseX, mouseY)) hud.addKill(); //Костыль для проверки взаимодействия
    }
}
