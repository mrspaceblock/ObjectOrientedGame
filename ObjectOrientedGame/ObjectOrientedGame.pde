//Press Start font by Codeman38, downloaded from https://www.dafont.com/press-start.font

//Import libraries
import processing.sound.*;

//Toggle for the debug mode
boolean debugMode = false;

//Global scale for resizing sprites in this program
int globalScale = 48;

//Create the player object
Player player;

//Create enemy array list
ArrayList<Enemy> enemies;

//Create array list for enemy bullets
ArrayList<EnemyBullet> enemyBullets;

//Initial enemy spawn limit
int enemiesRow = 7;

//Player Score
int playerScore = 0;

//Lives and default lives
int defaultLives = 3;
int playerLives = defaultLives;

//Game level
int gameLevel = 1;

//Boolean to keep track if the game is active
boolean gameActive = false;

//Variable for the background image
PImage background;

//Variable for the HUD
PImage hud;

//Variable for the victory text
PImage wellDone;

//Variable for the title screen
PImage titleScreen;

//Variable for the game over screen
PImage gameOver;

//Variable for the lives counter (since I am not allowed to use text)
PImage livesImage[];

//Variable for tracking the y position of the background, we use this so that if it reaches 0 we loop the background back
float backgroundY;

//Screen sides
float leftSide;
float rightSide;

//Create font variable
PFont pressStart;

//Variables for the interval timer
float intervalTimerLength = 180;
float intervalTimerValue = 0;

//Variables for the game over timer
float gameOverTimerLength = 300;
float gameOverTimerValue = 0;

//Variables for spawning in the swooping enemy
float swoopingTimerLength = 300;
float swoopingTimerValue = 0;


//Create sound effects
SoundFile playerShoot;
SoundFile enemyKill;
SoundFile mainTheme;
SoundFile death;
SoundFile swooping;

SoundFile victory;

void setup() {

  //Set imageMode to CENTER right away to prevent images from rendering incorrectly
  imageMode(CENTER);

  //Set the title of the window
  surface.setTitle("Galaxias");

  //Set the size of the screen
  size(1280, 1024);

  //Set the coordinates for the left and right sides of the screen
  leftSide = width/4 + 20 + 44;
  rightSide = width * 3/4 - 20 - 44;

  //Initialize the font used by the game
  //Learned how to load a font file from the Processing Documentation: https://processing.org/reference/createFont_.html
  pressStart = createFont("prstartk.ttf", 64);
  //Set the text font to pressStart
  textFont(pressStart);

  //Initialize backgroundY variable
  backgroundY = 0;

  //Load the image for the background
  background = loadImage("starBackground.png");
  hud = loadImage("hud.png");

  //Initialize the lives counter display
  livesImage = new PImage[4];

  //Load in elements that appear over the hud
  wellDone = loadImage("wellDone.png");
  titleScreen = loadImage("titleScreen.png");
  gameOver = loadImage("gameOver.png");

  livesImage[0] = loadImage("playerLivesCounter0.png");
  livesImage[1] = loadImage("playerLivesCounter1.png");
  livesImage[2] = loadImage("playerLivesCounter2.png");
  livesImage[3] = loadImage("playerLivesCounter3.png");

  //Initialize Sound Effects
  playerShoot = new SoundFile(this, "laserShoot.wav");
  enemyKill = new SoundFile(this, "enemyKill.wav");
  mainTheme = new SoundFile(this, "galaxias.wav");
  swooping = new SoundFile(this, "swooping.wav");
  victory = new SoundFile(this, "victory.wav");
  death = new SoundFile(this, "death.wav");
}

void draw() {
  //If debug mode is on, then print to the console the location of the mouse every frame
  if (debugMode) {
    println("("+mouseX+","+mouseY+")");
  }
  //Set the background colour
  background(0);

  //Render the background
  renderBackground();

  //Check if the game is active
  if (gameActive) {

    //Display the player and handle the player functions
    player.displayPlayer();
    player.handlePlayer();


    //Iterate through every enemy in the arrayList
    for (int i = 0; i < enemies.size(); i++) {
      //Check if there are any collisions between the enemy and the player
      player.enemyCollisionCheck(enemies.get(i));
      //Check if there are any collisions between enemy bullets and the player
      //player.bulletCollisionCheck(enemies.get(i).bullets.get(0));

      //Display the enemy
      enemies.get(i).displayEnemy();
      //Handle the enemy
      enemies.get(i).handleEnemy(player);
      //Check if there are collisions between the player bullets and the enemy
      bulletToEnemyCollision(enemies, i);
    }

    //Update the enemy bullets
    for (int i = 0; i < enemyBullets.size(); i++) {
      //Check if the bullets are colliding with the player
      player.bulletCollisionCheck(enemyBullets.get(i));

      //Display the bullet
      enemyBullets.get(i).displayBullet();

      //Handle the bullets
      enemyBullets.get(i).handleBullet();

      //Check if that bullet is outside the screen
      if (enemyBullets.get(i).pos.y > height) {
        //Remove the bullet
        enemyBullets.remove(i);
      }
    }

    //Increase swoopingTimerValue by 1 every frame
    swoopingTimerValue++;

    //Logic for the intervalTimer and swoopingTimer
    timerLogic();

    //Check if all the enemies are dead
    if (enemies.size() <= 0) {
      intervalTimerValue++;
    }

    //Add the hud above everything else in the game, and run the handleStats() function
    image(hud, width/2, height/2);
    handleStats();

    //Draw the lives counter
    image(livesImage[playerLives], 1100, 654, globalScale*3, globalScale);

    //Check if the player is dead
    if (!player.isAlive && playerLives <= 0) {
      //Show the game over screen, and begin the restart timer
      handleGameOver();
    }
  }

  //Otherwise, if the game isn't active
  else {

    //Add the hud above everything else in the game
    image(hud, width/2, height/2);

    //Show the main title of the game, and press start
    image(titleScreen, width/2, height/2);

    //Track if the player has pressed the start button
    startGame();
  }
}

//KeyPressed Function
void keyPressed() {
  //If the game is active
  if (gameActive) {
    //Handle the player's key presses
    player.handleKeyPress();
  }
}
//KeyReleased Function
void keyReleased() {
  //If the game is active
  if (gameActive) {
    //Handle the player's key releases
    player.handleKeyRelease();
  }
}

//A function that starts the game when the start button is pressed
void startGame() {
  //Check if there is a key being pressed, and if the key is 1 (the Player 1 start button on the arcade cabinet)
  if (keyPressed && key == '1') {
    //Initialize the player object
    player = new Player();

    //Initialize enemy array list
    enemies = new ArrayList<Enemy>();

    //Initialize the enemy bullet array list;
    enemyBullets = new ArrayList<EnemyBullet>();

    //Spawn in the enemies
    spawnEnemies();

    //Reset the player score
    playerScore = 0;

    //Reset the player lives
    playerLives = defaultLives;

    //Reset the game level
    gameLevel = 1;

    //Set the intervalTimerValue to 0, just incase if another previous game didn't get the timer to finish
    intervalTimerValue = 0;

    //Play the main theme
    mainTheme.loop();

    //Then finally, set gameActive to true, starting the game
    gameActive = true;
  }
}

//Function for handling timer logic
void timerLogic() {
  //Check if the player is alive
  if (player.isAlive) {
    //At 5 frames
    if (intervalTimerValue == 5) {
      //Increase the game level
      gameLevel++;

      //Play victory jingle
      victory.play();
    }

    //Simple if statement to show the well done text, but only for a certain amount of time
    if (intervalTimerValue >= 5) {
      image(wellDone, width/2, height/2);
    }

    //Once the intervalTimeValue finishes
    if (intervalTimerValue == intervalTimerLength) {
      //Spawn Enemies
      spawnEnemies();

      //Reset the swooping timer
      swoopingTimerValue = 0;

      //Reset the timer value back to 0
      intervalTimerValue = 0;
    }

    //Spawning in the swooping enemy
    if (swoopingTimerValue == swoopingTimerLength) {
      //Check if there are at least two enemies on screen
      if (enemies.size() >= 2) {
        //Essentially, flip a 2-sided coin to see if we can spawn the enemy (1/2 chance)
        if (random(0, 2) > 1) {
          enemies.add(new Enemy(random(leftSide + 10, rightSide - 10), 10, 1));
        }
        //Reset the timer
        swoopingTimerValue = 0;
      }
    }
  }
}

//Function to display the game's scrolling star backdrop
void renderBackground() {
  //Create the image of the background on the screen
  image(background, width/2, backgroundY);

  //Move the background down
  backgroundY += 4;

  //Check if backgroundY is bigger than or equal to height, this is so that we can make it infinitely scroll
  if (backgroundY >= height) {
    //Set it back to its default value, which is around half-screen
    backgroundY = 0;
  }
}

//Function to display the game over screen, and also to start counting down a game over timer
void handleGameOver() {
  //Display the game over screen
  image(gameOver, width/2, height/2);

  //Play the death sound effect for the player but at value 0 of the timer
  if (gameOverTimerValue == 0) {
    death.play();
  }

  //Stop the main theme music
  mainTheme.stop();

  //Start counting down the game over timer
  gameOverTimerValue++;

  //Check if the game over timer value has reached the max length
  if (gameOverTimerValue == gameOverTimerLength) {
    //Reset everything

    //Set gameOverTimerValue to 0
    gameOverTimerValue = 0;

    //Set gameActive to false
    gameActive = false;
  }
}

//Function specifically to handle enemy collisions with the bullets, needs the array list to work
void bulletToEnemyCollision(ArrayList<Enemy> enemies, int select) {
  //Check if that enemy has been hit
  if (enemies.get(select).isHit) {
    //Check the enemy type
    if (enemies.get(select).enemyType == 0) {

      //Add to the player score, we do this once the timerValue is 1 so that it is only ran once
      if (enemies.get(select).despawnTimerValue == 1) {
        playerScore += 100;
      }

      //See if the enemy's timer has run out, so that they may be removed from the game
      if (enemies.get(select).despawnTimerValue > enemies.get(select).despawnTimerLength) {
        enemies.remove(select);
      }
    } else {

      //Add to the player score
      playerScore += 250;

      //if they have been hit, then remove them from the enemy arrayList
      enemies.remove(select);
    }
  }
}

//Function for handling the stats shown on the main hud
void handleStats() {
  //Text settings
  //Set the fill colour to white
  fill(255);
  //Set the text size to 32
  textSize(32);
  //Set the text alignment to CENTER,CENTER
  textAlign(CENTER, CENTER);

  //Display the score
  text(playerScore, 1100, 268);

  //Display the level
  text(gameLevel, 1100, 461);
}

//Function for spawning enemies
void spawnEnemies() {
  for (int j = 0; j < 3; j++) {
    for (int i = 0; i < enemiesRow; i++) {
      enemies.add(new Enemy((leftSide+40) + (i*72), 100 + (80 * j), 0));
    }
  }
}
