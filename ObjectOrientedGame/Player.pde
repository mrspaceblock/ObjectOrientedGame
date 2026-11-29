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

  Player() { //Constructor for the player class
    pos = new PVector(width/2, height-30);  //The player's spawn location
    moveSpeed = 5.0; //Set the movement speed
    isAlive = true; //Set the player to alive
    
    imageMode(CENTER);
    playerImage = loadImage("player.png"); //Load the player's image
  }

  void displayPlayer() {
    image(playerImage,pos.x,pos.y,globalScale,globalScale);
    //ellipse(pos.x, pos.y, 50, 50);
  }

  //Functions to handle key presses and releases
  
  //Function for handling key presses
  void handleKeyPress() {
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
  }
  //Function for handling key releases
  void handleKeyRelease() {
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

  void handlePlayer() {
    if (playerLives > 0) { //Check if the player still has lives
      if (isAlive) { //Check if the player is alive


        if (goLeft) { //Check if the player is going left
          pos.x -= moveSpeed; //Move the player left
        }
        if (goRight) { //Check if the player is going right
          pos.x += moveSpeed; //Move the player right
        }
      }
    }
  }


}
