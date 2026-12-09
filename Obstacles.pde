class Obstacle {
  // variables
  PVector pos;
  boolean armed;

  Obstacle(float startX, float startWorldY) {
    // constructor
    pos = new PVector(startX, startWorldY);
    armed = true;
  }
  
// move Y based on hook's position phase
  float getScreenY() {
    return hook.middleScreenY + (pos.y - hook.effectiveDepth);
  }
  void display() {
    noStroke();
    fill(100);
    rect(pos.x - 15, getScreenY() - 15, 30, 30);
  }
}
