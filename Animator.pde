class Animator {
  PImage[] frames;
  int frameIndex = 0;
  int animationTimer = 0;
  int frameDelay; // Задержка между кадрами в миллисекундах
  boolean isPlaying = true;

  Animator(PImage[] frames, int frameDelay) {
    this.frames = frames;
    this.frameDelay = frameDelay;
  }

  void update() {
    if (!isPlaying || frames == null || frames.length == 0) return;
    
    if (millis() - animationTimer >= frameDelay) {
      frameIndex = (frameIndex + 1) % frames.length; // Циклический переход
      animationTimer = millis();
    }
  }

  PImage getCurrentFrame() {
    return frames[frameIndex];
  }
  
  void reset() {
    frameIndex = 0;
    animationTimer = millis();
  }
}
