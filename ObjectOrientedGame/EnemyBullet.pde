//class PlayerBullet {
  
//  //Position for the bullet
//  PVector pos; 
  
//  //The speed which the bullet will move at
//  float moveSpeed;
  
//  //Image for the bullet
//  PImage bulletImage;
  
//  //Collision point for the bullet
//  PVector collisionPoint;
  
//  //Constructor
//  PlayerBullet(float tempX, float tempY){
//    //Initialize pos to the coordinates of tempX and tempY
//    pos = new PVector(tempX,tempY);
    
//    //Initialize the moveSpeed variable
//    moveSpeed = 15.0;
    
//    //Set the image mode to CENTER
//    imageMode(CENTER);
    
//    //Load the bullet sprite
//    bulletImage = loadImage("playerBullet.png");
    
//    //Initialize collision point variable
//    collisionPoint = new PVector(pos.x,pos.y-25);
    
//  }
  
//  //Function to display the bullet
//  void displayBullet() {
//   //Make the image on the screen using pos for the position, and using globalScale to scale it up to the proper size
//   image(bulletImage,pos.x,pos.y,globalScale,globalScale); 
   
//   //If debug mode is on, show collision boxes
//   if (debugMode){
//     noFill();
//     stroke(255,0,0);
//     strokeWeight(10);
     
//     //Collision point for the bullet
//     point(collisionPoint.x,collisionPoint.y);
     
//   }
    
//  }
  
//  //Function for handling the bullet's movement and collision detection
//  void handleBullet(){
//    //Move the bullet upward by subtracting moveSpeed from pos.y
//    pos.y -= moveSpeed;
    
//    //PUT ENEMY COLLISION DETECTION HERE
//    collisionPoint = new PVector(pos.x,pos.y-25);
    
//  }
  
//}
