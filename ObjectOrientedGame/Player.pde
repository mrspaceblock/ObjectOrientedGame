class Player {

  PVector pos; //The player's position
  boolean isAlive; //Boolean to keep track if the player is alive

  //Movement variables
  float moveSpeed; //The player's movement speed

  boolean goLeft = false;
  boolean goRight = false;

  //Image variables
  PImage playerImage; //The player's sprite

  //ArrayList of PlayerBullet Objects
  ArrayList<PlayerBullet> bullets;

  //Variable to cap the amount of bullets on screen
  int bulletLimit = 2;

  //Collision box size
  PVector collisionSize;

  Player() { //Constructor for the player class
    pos = new PVector(width/2, height-120);  //The player's spawn location

    moveSpeed = 7; //Set the movement speed
    isAlive = true; //Set the player to alive

    //Set the image mode to CENTER
    imageMode(CENTER);

    //Load the player's image
    playerImage = loadImage("player.png");

    //Initialize the player bullet ArrayList
    bullets = new ArrayList<PlayerBullet>();

    //Initialize collision box size variable
    collisionSize = new PVector(25, 25);
  }

  //Function for displaying the player
  void displayPlayer() {

    //Check if the bullet arrayList is not empty
    if (bullets.size() != 0) {
      //Look through every bullet object inside the array list
      for (int i = 0; i < bullets.size(); i++) {
        bullets.get(i).displayBullet();
      }
    }
    //By the way, we render the bullet first so that it render below the player

    //Create the sprite for the enemy on the screen
    image(playerImage, pos.x, pos.y, globalScale, globalScale);
    //ellipse(pos.x, pos.y, 50, 50);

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

  //Function for handling key presses
  void handleKeyPress() {
    //Check if the player is alive
    if (isAlive) {
      //If the player presses a
      if (key == 'a') {
        //Then go left
        goLeft = true;
      }
      //If the player presses d
      if (key == 'd') {
        //Then go right
        goRight = true;
      }

      //Shoot a bullet if v is pressed
      if (key == 'v') {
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
      if (key == 'a') {
        //Then stop going left
        goLeft = false;
      }
      //If the player releases d
      if (key == 'd') {
        //Then stop going right
        goRight = false;
      }
    }
  }

  void handlePlayer() {
    if (playerLives > 0) { //Check if the player still has lives
      if (isAlive) { //Check if the player is alive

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
      }
    }
  }

  //A function to check collisions between the player and an enemy
  void enemyCollisionCheck(Enemy enemy) {

    //Collision detection between two squares was learned from https://www.jeffreythompson.org/collision-detection/rect-rect.php

    //Before anything, check if the player is alive. We don't want the enemies "beating a dead spaceship" now do we?
    if (isAlive) {
      //Then, check if the collision box for the enemy is inside the player collision box
      if (pos.x + collisionSize.x/2 >= enemy.pos.x - enemy.collisionSize.x/2 //Player right edge past enemy left edge
        && pos.x - collisionSize.x/2 <= enemy.pos.x + enemy.collisionSize.x/2 //Player left edge past enemy right edge
        && pos.y + collisionSize.y/2 >= enemy.pos.y - enemy.collisionSize.y/2 //Player bottom past enemy top
        && pos.y - collisionSize.y/2 <= enemy.pos.y + enemy.collisionSize.y/2) //Player top past enemy bottom
      {
        //Set isAlive to false, killing the player
        isAlive = false;
        
        //PUT SOMETHING FOR A TIMER HERE TO RESPAWN THE PLAYER
        
      }
    }
  }
}
