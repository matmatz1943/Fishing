class BloodEffect {
  PVector pos;
  int frame;
  int frameTimer;

  BloodEffect(float startX, float startWorldY) {
    pos = new PVector(startX, startWorldY);
    frame = 0;
    frameTimer = 0;
  }

  float getScreenY() {
    return hook.middleScreenY + (pos.y - hook.effectiveDepth);
  }

  void update() {
    frameTimer = frameTimer + 1;
    if (frameTimer > 7) {
      frameTimer = 0;
      frame = frame + 1;
    }
  }

  boolean isFinished() {
    return frame >= 3;
  }

  void display() {
    if (frame < 3) {
      float cellWidth = bloodSheetImg.width / 3.0;
      float cellHeight = bloodSheetImg.height;

      int left = int(frame * cellWidth);
      int top = 0;
      int right = int((frame + 1) * cellWidth);
      int bottom = int(cellHeight);

      image(bloodSheetImg, pos.x - 15, getScreenY() - 15, 150, 150, left, top, right, bottom);
    }
  }
}
