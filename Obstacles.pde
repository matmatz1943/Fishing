class Obstacle {
  PVector pos;
  boolean armed;
  int variant;
  
  Obstacle(float startX, float startWorldY) {
    pos = new PVector(startX, startWorldY);
    armed = true;
    variant = int(random(2));
  }
  
  float getScreenY() {
    return hook.middleScreenY + (pos.y - hook.effectiveDepth);
  }
  
  void display() {
    float cellWidth = obstacleListImg.width / 2.0;
    float cellHeight = obstacleListImg.height;

    int left = int(variant * cellWidth);
    int top = 0;
    int right = int((variant + 1) * cellWidth);
    int bottom = int(cellHeight);
    
    image(obstacleListImg, pos.x - obstacleImgWidth/2, getScreenY() - obstacleImgHeight/2 - 20, obstacleImgWidth, obstacleImgHeight, left, top, right, bottom);
    // img, X, Y, W, H, crop for: L, T, R, B
    noFill();
    stroke(255, 0, 0, 80);
    rect(pos.x - 15, getScreenY() - 15, 30, 30);
  }
}
