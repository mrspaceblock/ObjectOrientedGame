class Player {

  PVector pos; //The player's position
  boolean isAlive; //Boolean to keep track if the player is alive

  //Boolean to keep track if the player can be hit or not
  boolean invulnerable = false;

  //Movement variables
  float moveSpeed; //The player's movement speed

  boolean goLeft = false;
  boolean goRight = false;

  //Image variables
  PImage playerImage;
  PImage playerInvulnerableImage;
  PImage deadImage[];

  //Variable for tracking what frame of animation the player is on
  int playerFrame;

  //ArrayList of PlayerBullet Objects
  ArrayList<PlayerBullet> bullets;

  //Variable to cap the amount of bullets on screen
  int bulletLimit = 2;

  //Collision box size
  PVector collisionSize;

  //Variables for the respawn timer
  float respawnTimerLength = 180;
  float respawnTimerValue = 0;

  //Variables for invulnerability frames
  float iFramesTimerLength = 120;
  float iFramesTimerValue = 0;

  Player() { //Constructor for the player class
    pos = new PVector(width/2, height-120);  //The player's spawn location

    moveSpeed = 7; //Set the movement speed
    isAlive = true; //Set the player to alive

    //Set the image mode to CENTER
    imageMode(CENTER);

    //Load the player's image
    playerImage = loadImage("player.png");
    playerInvulnerableImage = loadImage("playerInvulnerable.png");

    //Initialize the death animation's array, and load the images for the death animation
    deadImage = new PImage[6];

    deadImage[0] = loadImage("playerDead0.png");
    deadImage[1] = loadImage("playerDead1.png");
    deadImage[2] = loadImage("playerDead2.png");
    deadImage[3] = loadImage("playerDead3.png");
    deadImage[4] = loadImage("playerDead4.png");
    deadImage[5] = loadImage("playerDead5.png");

    //Initialize the player bullet ArrayList
    bullets = new ArrayList<PlayerBullet>();

    //Initialize collision box size variable
    collisionSize = new PVector(25, 25);
  }

  //Function for displaying the player
  void displayPlayer() {
    //Check if the player is alive
    if (isAlive) {
      //Check if the bullet arrayList is not empty
      if (bullets.size() != 0) {
        //Look through every bullet object inside the array list
        for (int i = 0; i < bullets.size(); i++) {
          bullets.get(i).displayBullet();
        }
      }
      //By the way, we render the bullet first so that it render below the player

      //Create the sprite for the player on the screen
      //Check if the player is not invulnerable
      if (!invulnerable) {
        image(playerImage, pos.x, pos.y, globalScale, globalScale);
      } else {
        image(playerInvulnerableImage, pos.x, pos.y, globalScale, globalScale);
      }

      //If debug mode is on, show collision boxes
      if (debugMode) {
        noFill();
        stroke(0, 255, 0);
        strokeWeight(1);
        //Set rectMode to CENTER
        rectMode(CENTER);

        //Render the collision box
        rect(pos.x, pos.y, collisionSize.x, collisionSize.y);
      }
    }

    //Otherwise, the player is dead
    else {
      //Show each frame of the animation for 15 frames
      if (frameCount % 15 == 0) {
        playerFrame = (playerFrame + 1) % deadImage.length;
      }

      //Render the player's death animation
      image(deadImage[playerFrame], pos.x, pos.y, globalScale, globalScale);
    }
  }

  //Function for handling key presses
  void handleKeyPress() {
    //Check if the player is alive
    if (isAlive) {
      //If the player presses a
      if (key == 'a' || key == 'A') {
        //Then go left
        goLeft = true;
      }
      //If the player presses d
      if (key == 'd' || key == 'D') {
        //Then go right
        goRight = true;
      }

      //Shoot a bullet if v is pressed
      if (key == 'v' || key == 'V') {
        //If the size of the bullets array doesn't equal to the bulletLimit
        if (bullets.size() != bulletLimit) {
          //Create a new player bullet at the front of the player's ship
          bullets.add(new PlayerBullet(pos.x, pos.y - globalScale/2));
          //Play the sound effect for shooting
          playerShoot.play();
        }
      }
    }
  }
  //Function for handling key releases
  void handleKeyRelease() {
    //Check if the player is alive
    if (isAlive) {

      //If the player releases a
      if (key == 'a' || key == 'A') {
        //Then stop going left
        goLeft = false;
      }
      //If the player releases d
      if (key == 'd' || key == 'D') {
        //Then stop going right
        goRight = false;
      }
    }
  }

  void handlePlayer() {
    //Check if the player still has lives
    if (playerLives > 0) {

      //Check if the player is alive
      if (isAlive) {

        //Bullet shoot location
        //ellipse(pos.x,pos.y - globalScale/2,5,5);

        //Check if the bullet arrayList is not empty
        if (bullets.size() != 0) {
          //Look through every bullet object inside the array list
          for (int i = 0; i < bullets.size(); i++) {

            //Display and update the bullet
            bullets.get(i).handleBullet();

            //Check if the bullet is off-screen
            if (bullets.get(i).pos.y < 0) {
              //Remove the bullet from the array list
              bullets.remove(i);
            }
          }
        }

        //Limit the player to not allow them to go past the left or right sides of the screen
        pos.x = constrain(pos.x, leftSide + collisionSize.x, rightSide - collisionSize.x);

        if (goLeft) { //Check if the player is going left
          pos.x -= moveSpeed; //Move the player left
        }
        if (goRight) { //Check if the player is going right
          pos.x += moveSpeed; //Move the player right
        }

        //Check if the player is invulnerable, if they are, start counting down the timer
        if (invulnerable) {
          iFramesTimerValue++;
          //Once the timer ends
          if (iFramesTimerValue == iFramesTimerLength) {
            //Set the timer value to 0
            iFramesTimerValue = 0;
            
            //Make the player vulnerable again
            invulnerable = false;
          }
        }
      }

      //Otherwise, the player is dead
      else {
        
        //Make goLeft and goRight false, so that when the player respawns they don't just go shooting off one direction
        goLeft = false;
        goRight = false;
        
        //Remove all the bullets that are on screen, but first check if the arrayList isn't empty
        if (bullets.size() != 0){
          //Remove the first entry
          bullets.remove(0);
        }
        
        //Check if the player still has lives
        if (playerLives > 0) {
          //Start adding up to the respawn timer
          respawnTimerValue++;

          //1 frame after the player gets hit, play the death sound
          if (respawnTimerValue == 1) {
            death.play();
          }

          //Once the respawn timer has ended, respawn the player and put them back to their default point
          if (respawnTimerValue == respawnTimerLength) {
            //Reset the player position
            pos = new PVector(width/2, height-120);
            
            //Revive the player
            isAlive = true;
            
            //Make the player invulnerable for a bit
            invulnerable = true;

            //Set the respawn timer value to 0
            respawnTimerValue = 0;
          }
        }
      }
    }
  }

  //A function to check collisions between the player and an enemy
  void enemyCollisionCheck(Enemy enemy) {

    //Collision detection between two squares was learned from https://www.jeffreythompson.org/collision-detection/rect-rect.php

    //Before anything, check if the player is alive. We don't want the enemies "beating a dead spaceship" now do we? Also check if they are not invulnerable
    if (isAlive && !invulnerable && !enemy.isHit) {
      //Then, check if the collision box for the enemy is inside the player collision box
      if (pos.x + collisionSize.x/2 >= enemy.pos.x - enemy.collisionSize.x/2 //Player right edge past enemy left edge
        && pos.x - collisionSize.x/2 <= enemy.pos.x + enemy.collisionSize.x/2 //Player left edge past enemy right edge
        && pos.y + collisionSize.y/2 >= enemy.pos.y - enemy.collisionSize.y/2 //Player bottom past enemy top
        && pos.y - collisionSize.y/2 <= enemy.pos.y + enemy.collisionSize.y/2) //Player top past enemy bottom
      {
        //Set isAlive to false, killing the player
        isAlive = false;

        //check if the player lives is already at 0
        if (playerLives <= 0) {
          //Set it to zero to prevent the enemies from reducing it to negative numbers
          playerLives = 0;
        }
        //Otherwise, reduce it by 1
        else {
          playerLives--;
        }
      }
    }
  }
  
    //A function to check collisions between the player and an enemy bullet
  void bulletCollisionCheck(EnemyBullet bullet) {

    //Before anything, check if the player is alive. We don't want the enemies "beating a dead spaceship" now do we? Also check if they are not invulnerable
    if (isAlive && !invulnerable) {
      //Then, check if the collision point for the enemy bullet is inside the player collision box
      if (bullet.collisionPoint.x > pos.x - collisionSize.x/2 &&
      bullet.collisionPoint.x < pos.x + collisionSize.x/2 &&
      bullet.collisionPoint.y > pos.y - collisionSize.y/2 &&
      bullet.collisionPoint.y < pos.y + collisionSize.y/2)
      {
        //Set isAlive to false, killing the player
        isAlive = false;

        //check if the player lives is already at 0
        if (playerLives <= 0) {
          //Set it to zero to prevent the enemies from reducing it to negative numbers
          playerLives = 0;
        }
        //Otherwise, reduce it by 1
        else {
          playerLives--;
        }
      }
    }
  }
}
