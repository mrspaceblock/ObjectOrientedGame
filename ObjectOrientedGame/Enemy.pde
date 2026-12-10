class Enemy {

  //Position
  PVector pos;

  //Velocity
  PVector vel;

  //Max velocity
  float maxVelocity;
  float maxVelocitySwooping;

  //Acceleration
  float acc;

  //Direction
  int direction = 1;

  //Enemy Type
  int enemyType; //0 = regular, 1 = swooping

  //Collision box size
  PVector collisionSize;

  //Image variables
  PImage enemyRegular[];
  PImage enemySwooping[];

  //Variable for tracking what frame of animation the enemy is on
  int enemyFrame;

  //Variable for tracking if the enemy has been hit
  boolean isHit = false;

  //Enemy shot timer
  float shotTimerLength = 120; //how much to count up to
  float shotTimerValue = 0; //this one is going to count up

  //Enemy despawn timer
  float despawnTimerLength = 15; //how much to count up to
  float despawnTimerValue = 0; //this one is going to count up

  //NOTE: Acceleration is only used for the swooping enemy type, the regular one only uses velocity and position

  //Constructor for the enemy
  Enemy(float tempX, float tempY, int type) {

    //Initialize position
    pos = new PVector(tempX, tempY);

    //Initialize velocity
    vel = new PVector(1, 1);
    maxVelocity = 15;
    maxVelocitySwooping = 5;

    //Initialize acceleration
    acc = 0.15;

    //Set the enemy type, if it is above 1, then we default to 0 as a fallback
    if (type > 1) {
      type = 0;
    }
    enemyType = type;

    //Load in images

    //Animations
    enemyRegular = new PImage[2];
    enemySwooping = new PImage[2];

    //Load the animations
    //Regular: ID = 0
    enemyRegular[0] = loadImage("regularEnemy0.png");
    enemyRegular[1] = loadImage("regularEnemy1.png");

    //Swooping: ID = 1
    enemySwooping[0] = loadImage("swoopingEnemy0.png");
    enemySwooping[1] = loadImage("swoopingEnemy1.png");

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
    } else if (enemyType == 1) { //Swooping
      //Render the enemy on screen
      //Check where the enemy is in relation to the player
      //Enemy is to the left of the player
      if (pos.x < player.pos.x) {
        image(enemySwooping[1], pos.x, pos.y, globalScale*1.5, globalScale*1.5);
      }
      //Otherwise, enemy is to the right of the player
      else {
        image(enemySwooping[0], pos.x, pos.y, globalScale*1.5, globalScale*1.5);
      }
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

    //Constrain the enemy so it doesn't go off screen
    pos.x = constrain(pos.x, leftSide + 5, rightSide - 5);

    //Calculate the shot timer length by looking at the game level
    shotTimerLength = 120 - (gameLevel - 1) * 2;

    //Make sure the shotTimerLength doesn't go below 60 (1 second)
    if (shotTimerLength < 60) {
      //Set it to 60
      shotTimerLength = 60;
    }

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
      if (vel.x > maxVelocity) {
        vel.x = maxVelocity;
      }

      //Move the enemy
      pos.x += vel.x * direction;

      //Increase the shot timer
      shotTimerValue++;

      //Once the shot timer reaches the end
      if (shotTimerValue == shotTimerLength) {
        //Spin a 8-sided die (1/8 chance)
        if (random(0, 8) > 7) {

          //Add an enemy bullet at the enemy's position
          enemyBullets.add(new EnemyBullet(pos.x, pos.y));

          //Reset the timer value
          shotTimerValue = 0;
        }

        //Otherwise, as in it failed the coin toss
        else {
          //Reset the timer value
          shotTimerValue = 0;
        }
      }


      //Check corners
      if (pos.x > rightSide - collisionSize.x || pos.x < leftSide + collisionSize.x) {
        //Change Direction
        direction *= -1;

        //Increase the enemy speed, and move them down a bit
        vel.x += (0.15 * gameLevel);
        pos.y += 30 + (gameLevel - 1) * 2;
      }
    } else if (enemyType == 1) { //Swooping

      //Play the sound effect
      if (!swooping.isPlaying()) {
        swooping.play();
      }

      //Cap the velocity of the enemy by the maxVelocity
      if (vel.x > maxVelocitySwooping) {
        vel.x = maxVelocitySwooping;
      }

      //Movement
      //Add acceleration to velocity, affected by direction
      vel.x += acc * direction;
      //Add velocity to position
      pos.x += vel.x;
      //Move the enemy downward
      pos.y += 1.5 + ((gameLevel - 1)/10);

      //Check if the enemy is within the player's hit box
      if (pos.x < player.pos.x + player.collisionSize.x && pos.x > player.pos.x - player.collisionSize.x) {
        //Move down a couple of pixels (swooping)
        pos.y += 3;
      }

      //Check where the enemy is in relation to the player
      //Enemy is to the left of the player
      if (pos.x < player.pos.x) {
        direction = 1;
      }
      //Otherwise, enemy is to the right of the player
      else {
        direction = -1;
      }
    }

    //Check if the enemy reached the bottom of the screen
    if (pos.y >= height) {
      //Send the enemy back to the top of the screen if they reach the bottom (and somehow didn't get the player)
      pos.y = 0;
    }

    //Despawning the enemy once they are hit
    if (isHit) {

      //Check if the enemy kill sound is playing
      if (!enemyKill.isPlaying()) {
        enemyKill.play();
      }

      //Change the enemy sprite to the dead one
      if (enemyType == 1) {
        enemySwooping[0] = loadImage("deadEnemy.png");
        enemySwooping[1] = loadImage("deadEnemy.png");
      } else {
        enemyRegular[0] = loadImage("deadEnemy.png");
        enemyRegular[1] = loadImage("deadEnemy.png");
      }


      //Set both velocity and acceleration to 0 so that the enemy doesn't move
      vel = new PVector(0, 0);
      acc = 0;
      //Start adding up to the timer
      despawnTimerValue++;
    }
  }
}
