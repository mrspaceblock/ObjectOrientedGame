class Enemy {

  //Position
  PVector pos;

  //Velocity
  PVector vel;

  //Max velocity
  float maxVelocity = 5;

  //Acceleration
  float acc;

  //Enemy Type
  int enemyType; //0 = regular, 1 = swooping

  //Collision box size
  PVector collisionSize;

  //Image variables
  PImage enemyImage; //The ememy's sprite

  //Variable for tracking if the enemy has been hit
  boolean isHit = false;

  //NOTE: Acceleration is only used for the swooping enemy type, the regular one only uses velocity and position

  //Constructor for the enemy
  Enemy(float tempX, float tempY, int type) {
    //Initialize position
    pos = new PVector(tempX, tempY);

    //Initialize velocity
    vel = new PVector(2, 2);

    //Set the image mode to CENTER
    imageMode(CENTER);

    //Load the enemy's image
    enemyImage = loadImage("enemyRegular.png");

    //Initialize acceleration
    acc = 0.1;

    //Set the enemy type, if it is above 1, then we default to 0 as a fallback
    if (type > 1) {
      type = 0;
    }
    enemyType = type;

    //Initialize collision box size variable
    collisionSize = new PVector(30, 30);
  }

  void displayEnemy() {
    image(enemyImage, pos.x, pos.y, globalScale, globalScale);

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
      
      //Check if the bullet is within the enemy's collision box
      //In depth: If the bullet's collision point is at any point within the enemy's collision box, then the enemy is marked as hit
      if (bullets.get(i).collisionPoint.x > pos.x - collisionSize.x/2 &&
        bullets.get(i).collisionPoint.x < pos.x + collisionSize.x/2 &&
        bullets.get(i).collisionPoint.y > pos.y - collisionSize.y/2 &&
        bullets.get(i).collisionPoint.y < pos.y + collisionSize.y/2) {
        //If that is the case, then the enemy is hit
        isHit = true;
      }
      
    }
    
    //Enemy behaviour
    //Check for enemy type
    if (enemyType == 0){ //Regular
      //Move the enemy
      pos.x += vel.x;
      
      //Check corners
      if (pos.x > rightSide || pos.x < leftSide){
        vel.x *= -1;
        pos.y += 30;
      }
      
    }
  }
}
