/** Узкий контракт для создания снарядов без зависимости Drone от реализации World. */
interface BulletSink {
    void addBullet(Bullet bullet);
}
