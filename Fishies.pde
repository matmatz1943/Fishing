class Fish {
  // variables
  PVector pos;
  int value;
  boolean caught;
  boolean lost;
  int catchOrder;

  int variant;
  float hitboxRadius;
  float imgWidth;
  float imgHeight;
  float vx;

  Fish(float startX, float startWorldY, int startValue, int fishVariant) {
    // constructor
    pos = new PVector(startX, startWorldY);
    value = startValue;
    caught = false;
    lost = false;
    catchOrder = -1; // -1 = not caught

    variant = fishVariant;
    if (variant == 0) {
      hitboxRadius = 10;
      imgWidth = 24;
      imgHeight = 18;
    } else if (variant == 1) {
      hitboxRadius = 13;
      imgWidth = 30;
      imgHeight = 22;
    } else {
      hitboxRadius = 16;
      imgWidth = 36;
      imgHeight = 26;
    }

    vx = random(1, 2);
    if (random(1) < 0.5) {
      vx = -vx;
    }
  }

  // move Y based on hooks position phase
  float getScreenY() {
    return hook.middleScreenY + (pos.y - hook.effectiveDepth);
  }

  // move left/right, turning at the board edge or near an obsticle
  void update() {
    if (caught || lost) {
      return;
    }

    pos.x = pos.x + vx;

    if (pos.x < imgWidth/2) {
      pos.x = imgWidth/2;
      vx = -vx;
    }
    if (pos.x > width - imgWidth/2) {
      pos.x = width - imgWidth/2;
      vx = -vx;
    }

    for (Obstacle o : obstacles) {
      float sameDepth = abs(pos.y - o.pos.y);
      float sameX = abs(pos.x - o.pos.x);
      if (sameDepth < 20 && sameX < 25) {
        vx = -vx;
      }
    }
  }

  void display() {
    if (lost) { // fish was mutilated by an obstacle + display is ended and no coin value at end of minigame from it
      return;
    }

    if (caught) { // attach fish to hook if caught, every additional fish caught during the minigame is added as cool chain every 20 pixels down the y axis
      float attachY = hook.screenY + 20 + catchOrder * 15;
      image(fishImgs.get(variant), hook.pos.x - imgWidth/2, attachY - imgHeight/2, imgWidth, imgHeight);

      // hitbox semi transparent for now
      noFill();
      stroke(255, 0, 0, 80);
      ellipse(hook.pos.x, attachY, hitboxRadius * 2, hitboxRadius * 2);
    } else {
      image(fishImgs.get(variant), pos.x - imgWidth/2, getScreenY() - imgHeight/2, imgWidth, imgHeight);

      // hitbox semi transparent for now
      noFill();
      stroke(255, 0, 0, 80);
      ellipse(pos.x, getScreenY(), hitboxRadius * 2, hitboxRadius * 2);
    }
  }
}
