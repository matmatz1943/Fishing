class Fish {
  // variables
  PVector pos;
  int value;
  boolean caught;
  boolean lost;
  int catchOrder;

  Fish(float startX, float startWorldY, int startValue) {
    // constructor
    pos = new PVector(startX, startWorldY);
    value = startValue;
    caught = false;
    lost = false;
    catchOrder = -1;
  }
  
// move Y based on hook's position phase
  float getScreenY() {
    return hook.middleScreenY + (pos.y - hook.effectiveDepth);
  }
  void display() {
    if (lost) { // fish was mutilated by an obstacle, its display is lost and you dont get it's value at end of minigame
      return;
    }
    noStroke();
    fill(100);
    if (caught) { // attach fish to hook below. for every additional fish caught during the minigame, add it 20 pixels below
      float attachY = hook.screenY + 20 + catchOrder * 15;
      ellipse(hook.pos.x, attachY, 20, 20);
    } else {
      ellipse(pos.x, getScreenY(), 20, 20);
    }
  }
}
