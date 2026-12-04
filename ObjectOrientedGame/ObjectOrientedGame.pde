
//Import libraries
import processing.sound.*;

import org.gamecontrolplus.gui.*;
import org.gamecontrolplus.*;
import net.java.games.input.*;

//Toggle for the debug mode
boolean debugMode = false;

ControlIO control;
ControlDevice gpad;


int globalScale = 48; //Global scale for resizing sprites in this program

Player player; //Create the player object

//Create enemy array list
ArrayList<Enemy> enemies;

float playerScore = 0;
float defaultLives = 3; //Set this to 3 for now

float playerLives = defaultLives;

boolean gameActive = true;

//Variable for the background image
PImage background;

//Variable for the HUD
PImage hud;

//Variable for tracking the y position of the background, we use this so that if it reaches 0 we loop the background back
float backgroundY;

//Screen sides
float leftSide;
float rightSide;

//Create sound effects
SoundFile playerShoot;
SoundFile enemyKill;

void setup() {

  surface.setTitle("Galaxias");

  //Set the size of the screen
  size(1280, 1024);
  
  //Set the coordinates for the left and right sides of the screen
  leftSide = width/4 + 20 + 44;
  rightSide = width * 3/4 - 20 - 44;

  //Initialize backgroundY variable
  backgroundY = 0;

  //Initialize the player object
  player = new Player();
  
  //Initialize enemy array list
  enemies = new ArrayList<Enemy>();
  
  //REMOVE THIS LATER
  enemies.add(new Enemy(width/2, height/2, 0));

  //Load the image for the background
  background = loadImage("starBackground.png");
  hud = loadImage("hud.png");

  //Initialize Sound Effects
  playerShoot = new SoundFile(this, "laserShoot.wav");
  enemyKill = new SoundFile(this, "enemyKill.wav");

  //Detecting a controller

  //Initialize ControlIO
  control = ControlIO.getInstance(this);

  //If it can't find a controller
  if (gpad == null) {
    println("NO CONTROLLER");
  }
}

void draw() {

  //Set the background colour
  background(0);

  //Render the background
  renderBackground();

  player.displayPlayer();
  player.handlePlayer();
  
  
  //Iterate through every enemy in the arrayList
  for (int i = 0; i < enemies.size(); i++){
  enemies.get(i).displayEnemy();
  enemies.get(i).handleEnemy(player);
  bulletToEnemyCollision(enemies,i);
  }
  
  image(hud,width/2,height/2);
}

void keyPressed() {
  if (gameActive) {
    player.handleKeyPress();
  }
}
void keyReleased() {
  if (gameActive) {
    player.handleKeyRelease();
  }
}

void renderBackground() {
  if (gameActive) {
    //Create the image of the background on the screen
    image(background, width/2, backgroundY);
    
    
    //rectMode(CORNERS);
    //rect(0,0,leftSide,height);
    //rect(width,0,rightSide,height);

    //Move the background down
    backgroundY += 4;

    //Check if backgroundY is bigger than or equal to height, this is so that we can make it infinitely scroll
    if (backgroundY >= height) {
      //Set it back to its default value, which is around half-screen
      backgroundY = 0;
    }
  }
}

//Function specifically to handle enemy collisions with the bullets, needs the array list to work
void bulletToEnemyCollision(ArrayList<Enemy> enemies, int select){
  //Check if that enemy has been hit
  if (enemies.get(select).isHit){
    //Check the enemy type
    if(enemies.get(select).enemyType == 0){
      //if they have been hit, then remove them from the enemy arrayList
      
      //ADD SOMETHING FOR SCORE HERE LATER
      
      enemyKill.play();
      enemies.remove(select); 
    }
    else{
      //if they have been hit, then remove them from the enemy arrayList
      
      //ADD SOMETHING FOR SCORE HERE LATER
      
      enemies.remove(select); 
    }


  }
  
}
  
  
