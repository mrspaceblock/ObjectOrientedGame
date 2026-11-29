class PlayerBullet {
  
  //Position for the bullet
  PVector pos; 
  
  //The speed which the bullet will move at
  float moveSpeed;
  
  //Image for the bullet
  PImage bulletImage;
  
  //Constructor
  PlayerBullet(float tempX, float tempY){
    //Initialize pos to the coordinates of tempX and tempY
    pos = new PVector(tempX,tempY);
    
    //Initialize the moveSpeed variable
    moveSpeed = 20.0;
    
    //Set the image mode to CENTER
    imageMode(CENTER);
    
    //Load the bullet sprite
    bulletImage = loadImage("playerBullet.png");
  }
  
  //Function to display the bullet
  void displayBullet() {
   //Make the image on the screen using pos for the position, and using globalScale to scale it up to the proper size
   image(bulletImage,pos.x,pos.y,globalScale,globalScale); 
    
  }
  
  //Function for handling the bullet's movement and collision detection
  void handleBullet(){
    //Move the bullet upward by subtracting moveSpeed from pos.y
    pos.y -= moveSpeed;
    
    //PUT ENEMY COLLISION DETECTION HERE
    
  }
  
}
