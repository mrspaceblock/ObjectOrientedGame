
int globalScale = 32; //Global scale for resizing sprites in this program

Player player; //Create the player object

float playerScore = 0;
float defaultLives = 3; //Set this to 3 for now

float playerLives = defaultLives;

boolean gameActive = true;

void setup() {
  size(1280/2, 1024/2); //Set the size of the screen
  player = new Player(); //Initialize the player object
}

void draw() {
  background(0); //Set the background colour

  player.displayPlayer();
  player.handlePlayer();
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
