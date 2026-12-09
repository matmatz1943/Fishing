class Hook {
  // variables
  PVector pos;
  float topScreenY;
  float middleScreenY;
  float bottomScreenY;
  float screenY;
  float depth;
  float effectiveDepth;
  float transitionRange;
  float baseDescendSpeed;
  float descendSpeed;
  float transitionSpeed;
  float steerSpeed;
  boolean steerLeft;
  boolean steerRight;
  boolean isReeling;
  boolean runFinished;
  float maxDepth;
  
  Hook(float startX, float startScreenY) {
    // constructor
    pos = new PVector(startX, startScreenY);
    topScreenY = startScreenY;
    middleScreenY = height / 2;
    bottomScreenY = height - 40;
    screenY = topScreenY;
    depth = 0;
    effectiveDepth = 0;
    transitionRange = 250;
    baseDescendSpeed = 3;
    descendSpeed = baseDescendSpeed;
    transitionSpeed = 5;
    steerSpeed = 3;
    maxDepth = 6000;
    isReeling = false;
    runFinished = false;
  }
  
  // steering functionality system
  void update() {
    if (steerLeft) {
      pos.x = pos.x - steerSpeed;
    }
    if (steerRight) {
      pos.x = pos.x + steerSpeed;
    }
    pos.x = constrain(pos.x, 0, width);
    
    // hook speed change to offset the moving obstacles which make the hook appear faster
    float currentSpeed;
    if (isReeling == false) {
      if (depth < transitionRange || depth > maxDepth - transitionRange) {
        currentSpeed = transitionSpeed;
      } else {
        currentSpeed = descendSpeed;
      }
    } else {
      currentSpeed = descendSpeed;
    }
    
    // ignore flat speed change when reeling, so ramped reeling speed is prioritized
    if (isReeling == false) {
      depth = depth + currentSpeed;
      if (depth > maxDepth) {
        isReeling = true;
      }
    } else {
      depth = depth - currentSpeed;
      if (descendSpeed < 7.5) {
        descendSpeed = descendSpeed + 0.25;
      }
      if (depth <= 0) {
        depth = 0;
        isReeling = false;
        descendSpeed = baseDescendSpeed;
        runFinished = true;
      }
    }
    
    // if/else to decide screenY (obstacle/fish Y locations)
    if (depth <= transitionRange) {
      //depth 0 - transitionRange (0 - 250)
      screenY = map(depth, 0, transitionRange, topScreenY, middleScreenY);
    } else if (depth <= maxDepth - transitionRange) {
      //depth transitionRange - maxDepth-transitionRange (250 - max-250)
      screenY = middleScreenY;
    } else {
      //maxDepth-transitionRange - maxDepth (max-250 - max)
      screenY = map(depth, maxDepth - transitionRange, maxDepth, middleScreenY, bottomScreenY);
    }
    
    // effective depth line / constrain(depth, 250, max - 250)
    effectiveDepth = constrain(depth, transitionRange, maxDepth - transitionRange) - transitionRange;
  }
  
  void display() {
    image(hookLineImg, pos.x - hookLineImgWidth/2, -5, hookLineImgWidth, screenY+20); // image, X, Y, W, H

    // hitbox semi transparent for now
    noFill();
    stroke(255, 0, 0, 120);
    ellipse(pos.x, screenY, 16, 16);
  }
}
