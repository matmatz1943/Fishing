// global variables \\
Hook hook;

// arraylist global variable declarations
ArrayList<Fish> fishes;
ArrayList<Obstacle> obstacles;
ArrayList<Fish> caughtFish;

// other global variable declarations
String gameState = "MENU";
int totalCoins = 0;

void setup() {
  size(400, 400);
  // constructor
  hook = new Hook(width/2, 100);
  caughtFish = new ArrayList<Fish>();
  fishes = new ArrayList<Fish>();
  obstacles = new ArrayList<Obstacle>();
}

void draw() {
  background(255);
  
  // menu screen \\
  if (gameState.equals("MENU")) {
    //menu visuals and such one day
  }
  
  // minigame screen \\
  else if (gameState.equals("PLAYING")) {
    hook.update();
    hook.display();

    for (Fish f : fishes) {
      f.display();
    }
    for (Obstacle o : obstacles) {
      o.display();
    }
    
    // go through Fish object(s) currently in the fishes list, calling the current f
    for (Fish f : fishes) {
      // check if fish should be caught and if reeling should begin if not already / isnt lost by detecting the distance
      if (f.caught == false && f.lost == false) {
        float d = dist(hook.pos.x, hook.screenY, f.pos.x, f.getScreenY());
        if (d < 15) {
          f.caught = true;
          f.catchOrder = caughtFish.size();
          caughtFish.add(f);
          hook.isReeling = true;
        }
      }
    }
    
    // go through all Obstacle(s) currently in the obstacles list, calling the current o
    for (Obstacle o : obstacles) {
      // check if reeling phase should begin by detecting the distance
      float d = dist(hook.pos.x, hook.screenY, o.pos.x, o.getScreenY());
      if (d < 15) {
        if (o.armed) {
          if (hook.isReeling) {
            if (caughtFish.size() > 0) {
              Fish removedFish = caughtFish.remove(caughtFish.size() - 1);
              removedFish.caught = false;
              removedFish.lost = true;
            }
          } else {
            hook.isReeling = true;
          }
          o.armed = false;
        }
      } else {
        o.armed = true;
      }
    }
    
    if (hook.runFinished) { // play endRun and reset runFinished back to false
      endRun();
      hook.runFinished = false;
    }
  }
}

void endRun() {
  // add to invisible coin counter when runFinished
  int earned = 0;
  for (Fish f : caughtFish) {
    earned = earned + f.value;
  }
  totalCoins = totalCoins + earned;
  gameState = "MENU";
}

void startRun() {
  hook.pos.x = width/2;
  hook.depth = 0;
  hook.isReeling = false;
  hook.descendSpeed = hook.baseDescendSpeed;
  
  // constructor
  caughtFish = new ArrayList<Fish>();
  fishes = new ArrayList<Fish>();
  obstacles = new ArrayList<Obstacle>();
  
  //constructor & declaration
  float worldRange = hook.maxDepth - 2 * hook.transitionRange; // temp for testings

  for (int i = 0; i < 6; i++) {
    float fx = random(20, width - 20);
    float fy = random(20, worldRange - 20); // il change to having depth zones later with different fish and such instead of using the world range
    int fv = int(random(5, 20));
    fishes.add(new Fish(fx, fy, fv));
  }

  for (int i = 0; i < 4; i++) {
    float ox = random(20, width - 20);
    float oy = random(20, worldRange - 20); // il change to having depth zones later with different fish and such instead of using the world range
    obstacles.add(new Obstacle(ox, oy));
  }

  gameState = "PLAYING"; // minigame state
}

// steering hook left and/or right enable/disable switch + starting mini game from menu with m1 or space
void mousePressed() {
  if (gameState.equals("MENU")) {
    startRun();
  }
}
void keyPressed() {
  if (key == ' ') {
    if (gameState.equals("MENU")) {
      startRun();
    }
  }
  
  
  if (key == 'a') {
    hook.steerLeft = true;
  }
  if (key == 'd') {
    hook.steerRight = true;
  }
}

void keyReleased() {
  if (key == 'a') {
    hook.steerLeft = false;
  }
  if (key == 'd') {
    hook.steerRight = false;
  }
}
