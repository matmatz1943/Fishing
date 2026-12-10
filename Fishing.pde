// global variables \\
Hook hook;

// arraylist global variable declarations
ArrayList<Fish> fishes;
ArrayList<Obstacle> obstacles;
ArrayList<Fish> caughtFish;
ArrayList<PImage> fishImgs; // T1 T2 and T3
ArrayList<BloodEffect> bloodEffects;

// other global variable declarations
String gameState = "MENU";
int totalCoins = 0;
float layerTileHeight = 1000; // each tile/copy covers 1000 depth units

PImage menuBoatImg;
PImage underwaterBoatImg;
PImage hookLineImg;
PImage meterLabelImg;
PImage coinIconImg;
PImage layerImg;          // single tile image that il recolor for diff zones with tint()
PImage numberListImg;     // sprite sheet: digits in order 1,2,3,4,5,6,7,8,9,0
PImage obstacleListImg;  // sprite sheet w 2 obstacle variants
PImage bloodSheetImg;    // sprite sheet: 3 frame blood/death animation

// customizable sizes
float menuBoatWidth = 120;
float menuBoatHeight = 80;
float underwaterBoatWidth = 120;
float underwaterBoatHeight = 80;
float boatWorldY = 0;
float hookLineImgWidth = 20;
float obstacleImgWidth = 40;
float obstacleImgHeight = 90;
float digitWidth = 25;
float digitHeight = 25;

void setup() {
  size(400, 400);
  menuBoatImg = loadImage("main_boat.png");
  underwaterBoatImg = loadImage("minigame_boat.png");
  hookLineImg = loadImage("hook_and_line.png");
  meterLabelImg = loadImage("meter.png");
  coinIconImg = loadImage("coin.png");
  layerImg = loadImage("minigame_layer1.png");
  numberListImg = loadImage("number_list.png");
  obstacleListImg = loadImage("obstacle_list.png");
  bloodSheetImg = loadImage("fish_lost_anim.png");
  
  fishImgs = new ArrayList<PImage>();
  fishImgs.add(loadImage("T1_fish.png"));
  fishImgs.add(loadImage("T2_fish.png"));
  fishImgs.add(loadImage("T3_fish.png"));
  
  // constructor
  hook = new Hook(width/2, 100);
  caughtFish = new ArrayList<Fish>();
  fishes = new ArrayList<Fish>();
  obstacles = new ArrayList<Obstacle>();
  bloodEffects = new ArrayList<BloodEffect>();
}

void draw() {
  background(255);
  
  // menu screen \\
  if (gameState.equals("MENU")) {
    image(menuBoatImg, width/2 - menuBoatWidth/2, height/2 - menuBoatHeight/2, menuBoatWidth, menuBoatHeight);
  }
  
  // minigame screen \\
  else if (gameState.equals("PLAYING")) {
    hook.update();
    drawLayers();
    
    // underwater boat anchored at the surface
    float boatScreenY = hook.middleScreenY + (boatWorldY - hook.effectiveDepth);
    image(underwaterBoatImg, width/2 - underwaterBoatWidth/2 - 40, boatScreenY - underwaterBoatHeight/2 - 175, underwaterBoatWidth, underwaterBoatHeight);
    
    hook.display();
    
    // move fish left/right before checking collisions
    for (Fish f : fishes) {
      f.update();
    }

    for (Fish f : fishes) {
      f.display();
    }
    for (Obstacle o : obstacles) {
      o.display();
    }
    
    // update and display blood effects, removing finished ones
    for (BloodEffect b : bloodEffects) {
      b.update();
    }
    for (BloodEffect b : bloodEffects) {
      b.display();
    }
    for (int i = bloodEffects.size() - 1; i >= 0; i--) {
      if (bloodEffects.get(i).isFinished()) {
        bloodEffects.remove(i);
      }
    }
    
    // go through Fish object(s) currently in the fishes list, calling the current f
    for (Fish f : fishes) {
      // check if fish should be caught and if reeling should begin if not already / isnt lost by detecting the distance
      if (f.caught == false && f.lost == false) {
        float d = dist(hook.pos.x, hook.screenY, f.pos.x, f.getScreenY());
        if (d < f.hitboxRadius) {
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
              bloodEffects.add(new BloodEffect(o.pos.x - 50, o.pos.y - 20));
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
    
    // meter display (depth converted to meters scale)
    int meterValue = int(hook.depth / 100);
    drawNumber(meterValue, 60, 10);
    image(meterLabelImg, 100, 10, digitWidth, digitHeight);
    
    // coin display
    drawNumber(totalCoins, width - 60, 10);
    image(coinIconImg, width - 130, 10, digitWidth, digitHeight);
    
    if (hook.runFinished) { // play endRun and reset runFinished back to false
      endRun();
      hook.runFinished = false;
    }
  }
}

void drawNumber(int number, float x, float y) {
  int d1 = (number / 100) % 10;
  int d2 = (number / 10) % 10;
  int d3 = number % 10;
  
  float totalWidth = digitWidth * 3;
  float startX = x - totalWidth / 2;
  
  drawDigit(d1, startX, y);
  drawDigit(d2, startX + digitWidth, y);
  drawDigit(d3, startX + digitWidth * 2, y);
}

// pulls one digit's cell out of png
void drawDigit(int d, float x, float y) {
  int cellIndex;
  if (d == 0) {
    cellIndex = 9;
  } else {
    cellIndex = d - 1;
  }
  
  float cellWidth = numberListImg.width / 10.0;
  float cellHeight = numberListImg.height;
  
  int left = int(cellIndex * cellWidth);
  int top = 0;
  int right = int((cellIndex + 1) * cellWidth);
  int bottom = int(cellHeight);
  
  image(numberListImg, x, y, digitWidth, digitHeight, left, top, right, bottom);
}

void drawLayers() {
  for (int tile = 0; tile < 6; tile++) {
    int layerIndex;
    if (tile == 0) {
      layerIndex = 0;
    } else if (tile <= 4) {
      layerIndex = 1;
    } else {
      layerIndex = 2;
    }
    
    float tileWorldY = tile * layerTileHeight - hook.transitionRange;
    float tileScreenY = hook.middleScreenY + (tileWorldY - hook.effectiveDepth);
    
    if (layerIndex == 0) {
      tint(255, 255, 255); // zone1 = default color
    } else if (layerIndex == 1) {
      tint(190, 210, 255); // zone2 = cooler/dimmer
    } else {
      tint(90, 100, 150); // zone3 = dark
    }

    image(layerImg, -50, tileScreenY, width*1.25, layerTileHeight*1.25);
    noTint(); // reset so fish/obstacles/hook drawn after arent tinted too
  }
}

void endRun() {
  // add to coin counter when runFinished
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
  
  caughtFish = new ArrayList<Fish>();
  fishes = new ArrayList<Fish>();
  obstacles = new ArrayList<Obstacle>();
  bloodEffects = new ArrayList<BloodEffect>();
  
  float worldRange = hook.maxDepth - 2 * hook.transitionRange; // now 5500
  
  // zone boundaries, in the same worldY space fish/obstacles use
  float zone1End = 750;
  float zone2End = 4750;
  // zone 3 runs from zone2End to worldRange
  
  int zone1FishCount = 20;
  int zone2FishCount = 40;
  int zone3FishCount = 3;
  
  for (int i = 0; i < zone1FishCount; i++) {
    float fx = random(20, width - 20);
    float fy = random(20, zone1End - 20);
    int fv = 1; // worth 1 coin
    fishes.add(new Fish(fx, fy, fv, 0));
  }
  
  for (int i = 0; i < zone2FishCount; i++) {
    float fx = random(20, width - 20);
    float fy = random(zone1End + 20, zone2End - 20);
    int fv = int(random(10, 21)); // worth between 10-20 coins
    fishes.add(new Fish(fx, fy, fv, 1));
  }
  
  for (int i = 0; i < zone3FishCount; i++) {
    float fx = random(20, width - 20);
    float fy = random(zone2End + 20, worldRange - 20);
    int fv = int(random(30, 71)); // worth between 30-70 coins
    fishes.add(new Fish(fx, fy, fv, 2));
  }
  
  int obstacleCount = 25;
  for (int i = 0; i < obstacleCount; i++) {
    float ox = random(20, width - 20);
    float oy = random(20, worldRange - 20);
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
