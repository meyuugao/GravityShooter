abstract class Entity {
    float x; //Позиция центра сущности
    float y;

    float vx = 0; //Скорость по осям, px/сек
    float vy = 0;

    float radius; //Радиус для отрисовки и коллизий
    int hp; //Запас здоровья

    boolean alive = true; //Жива ли сущность

    boolean isDying = false; //Умирает с анимацией (переопределяется в Drone): труп безвреден и не убивается повторно


    Entity(float x, float y, float radius, int hp) { //Общая инициализация для всех врагов
        this.x = x;
        this.y = y;
        this.radius = radius;
        this.hp = hp;
    }

    abstract void update(float deltaTime); //Поведение сущности, своё у каждого врага

    abstract void render(); //Отрисовка сущности, своё у каждого врага

    void takeDamage(int amount) { //Получение урона, при нуле hp сущность умирает
        hp -= amount;

        if (hp <= 0) alive = false;
    }

    boolean isDead() { //Проверка смерти
        return !alive;
    }
}
