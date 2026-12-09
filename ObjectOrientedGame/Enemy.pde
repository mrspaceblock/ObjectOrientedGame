class Enemy {

  //Position
  PVector pos;

  //Velocity
  PVector vel;

  //Max velocity
  float maxVelocity;

  //Acceleration
  float acc;

  //Direction
  int direction = 1;

  //Enemy Type
  int enemyType; //0 = regular, 1 = swooping

  //Collision box size
  PVector collisionSize;

  //Image variables
  PImage enemyRegular[]; //The enemy's sprite
  PImage enemySwooping[];

  //Variable for tracking what frame of animation the enemy is on
  int enemyFrame;

  //Variable for tracking if the enemy has been hit
  boolean isHit = false;

  //Enemy despawn timer
  float timerLength = 15; //how much to count up to
  float timerValue = 0; //this one is going to count up

  //NOTE: Acceleration is only used for the swooping enemy type, the regular one only uses velocity and position

  //Constructor for the enemy
  Enemy(float tempX, float tempY, int type) {

    //Initialize position
    pos = new PVector(tempX, tempY);

    //Initialize velocity
    vel = new PVector(1, 1);
    maxVelocity = 15;

    //Initialize acceleration
    acc = 0.06;

    //Set the enemy type, if it is above 1, then we default to 0 as a fallback
    if (type > 1) {
      type = 0;
    }
    enemyType = type;

    //Load in images

    //Animations
    enemyRegular = new PImage[2];

    //Load the animations
    enemyRegular[0] = loadImage("regularEnemy0.png");
    enemyRegular[1] = loadImage("regularEnemy1.png");

    //Initialize collision box size variable
    collisionSize = new PVector(40, 40);
  }

  void displayEnemy() {
    //Before anything, set the image mode to CENTER
    imageMode(CENTER);

    //Show each frame of the animation for 30 frames
    if (frameCount % 30 == 0) {
      enemyFrame = (enemyFrame + 1) % enemyRegular.length;
    }

    //Check the enemy type
    if (enemyType == 0) { //Regular
      //Render the enemy on screen
      image(enemyRegular[enemyFrame], pos.x, pos.y, globalScale*1.5, globalScale*1.5);
    }

    //If debug mode is on, show collision boxes
    if (debugMode) {
      noFill();
      if (isHit) {
        stroke(0, 255, 255);
      } else {
        stroke(0, 255, 0);
      }
      strokeWeight(1);
      //Set rectMode to CENTER
      rectMode(CENTER);

      //Render the collision box
      rect(pos.x, pos.y, collisionSize.x, collisionSize.y);
    }
  }

  //Function for handling the enemies various mechanics, including behaviours, movement, and collision detection
  void handleEnemy(Player player) {
    //Getting access to the bullet array list from the player
    ArrayList<PlayerBullet> bullets = player.bullets;

    //Detecting collision with bullet
    //Iterate through every bullet in the bullet list
    for (int i = 0; i < bullets.size(); i++) {
      if (!isHit) {
        //Check if the bullet is within the enemy's collision box
        //In depth: If the bullet's collision point is at any point within the enemy's collision box, then the enemy is marked as hit
        if (bullets.get(i).collisionPoint.x > pos.x - collisionSize.x/2 &&
          bullets.get(i).collisionPoint.x < pos.x + collisionSize.x/2 &&
          bullets.get(i).collisionPoint.y > pos.y - collisionSize.y/2 &&
          bullets.get(i).collisionPoint.y < pos.y + collisionSize.y/2) {
          //If that is the case, then the enemy is hit
          isHit = true;
          bullets.remove(i);
        }
      }
    }

    //Enemy behaviour
    //Check for enemy type
    if (enemyType == 0) { //Regular
      //Cap the velocity of the enemy by the maxVelocity
      if (vel.x > maxVelocity){
        vel.x = maxVelocity;
      }
    
      //Move the enemy
      pos.x += vel.x * direction;
      

      //Check corners
      if (pos.x > rightSide - collisionSize.x || pos.x < leftSide + collisionSize.x) {
        direction *= -1;
        vel.x += (0.15 * gameLevel);
        pos.y += 30 + (gameLevel - 1) * 2;
        
      }

      //Check if the enemy reached the bottom of the screen
      if (pos.y >= height) {
        //Send the enemy back to the top of the screen if they reach the bottom (and somehow didn't get the player)
        pos.y = 0;
      }
    }

    //Despawning the enemy once they are hit
    if (isHit) {

      //Check if the enemy kill sound is playing
      if (!enemyKill.isPlaying()) {
        enemyKill.play();
      }

      //Change the enemy sprite to the dead one
      enemyRegular[0] = loadImage("deadEnemy.png");
      enemyRegular[1] = loadImage("deadEnemy.png");


      //Set both velocity and acceleration to 0 so that the enemy doesn't move
      vel = new PVector(0, 0);
      acc = 0;
      //Start adding up to the timer
      timerValue++;
    }
  }
}
