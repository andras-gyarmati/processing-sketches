ArrayList<Boid> boids;
int boidCount = 300;

void setup() {
  size(800, 600);
  boids = new ArrayList<Boid>();
  for (int i = 0; i < boidCount; i++) {
    boids.add(new Boid(random(width), random(height)));
  }
}

void draw() {
  background(51);
  for (Boid boid : boids) {
    boid.edges();
    boid.flock(boids);
    boid.update();
    boid.show();
  }
}


class Boid {
  PVector position;
  PVector velocity;
  PVector acceleration;
  float maxForce = 0.3;
  float maxSpeed = 4;

  float blinkUrge = 0; // Urge to blink, starts at 0
  float blinkThreshold = 1; // When urge reaches this value, the boid blinks
  boolean isBlinking = false;
  float blinkDuration = 0.1; // Duration of a blink in seconds
  float timeSinceBlink = 0; // Time since the last blink


  Boid(float x, float y) {
    position = new PVector(x, y);
    velocity = PVector.random2D();
    acceleration = new PVector();
    blinkUrge = random(blinkThreshold);
  }

  void edges() {
    if (position.x > width) position.x = 0;
    if (position.x < 0) position.x = width;
    if (position.y > height) position.y = 0;
    if (position.y < 0) position.y = height;
  }

  void flock(ArrayList<Boid> boids) {
    PVector alignment = align(boids);
    PVector cohesion = cohere(boids);
    PVector separation = separate(boids);

    acceleration.add(alignment);
    acceleration.add(cohesion);
    acceleration.add(separation);
  }

  void update() {
    position.add(velocity);
    velocity.add(acceleration);
    velocity.limit(maxSpeed);
    acceleration.mult(0);

    // Update blinking behavior
    blinkUrge += 1.0/frameRate; // Increase urge over time
    if (blinkUrge >= blinkThreshold) {
      blink();
    }

    if (isBlinking) {
      timeSinceBlink += 1.0/frameRate;
      if (timeSinceBlink >= blinkDuration) {
        isBlinking = false;
        timeSinceBlink = 0;
      }
    }
  }

  void blink() {
    float perceptionRadius = 25;
    isBlinking = true;
    blinkUrge = 0;
    timeSinceBlink = 0;

    // Increase the urge of nearby boids
    for (Boid other : boids) {
      float d = PVector.dist(position, other.position);
      if (other != this && d < perceptionRadius) {
        other.blinkUrge += 0.1 * other.blinkUrge; // Increase urge based on proximity
      }
    }
  }

  void show() {
    // Main body shape of the boid
    stroke(200);
    strokeWeight(1);
    fill(127, 127, 200, 150); // Normal color
    pushMatrix();
    translate(position.x, position.y);
    rotate(velocity.heading() + radians(90));
    beginShape();
    vertex(0, -7 * 2);
    vertex(-7, 7 * 2);
    vertex(7, 7 * 2);
    endShape(CLOSE);
    popMatrix();

    // Visualize the urge
    noFill();
    stroke(0, 255, 0); // Green color for urge visualization
    strokeWeight(2);
    ellipse(position.x, position.y, blinkUrge * 10, blinkUrge * 10); // The urge circle grows in size

    // Blinking effect as a flash of light that grows in size over the blink duration
    if (isBlinking) {
      float normalizedBlinkTime = timeSinceBlink / blinkDuration;
      float blinkSize = lerp(7 * 2, 7 * 2 * 2, normalizedBlinkTime); // Start small, end big
      float alpha = lerp(255, 0, normalizedBlinkTime); // Start opaque, end transparent
      fill(255, 255, 0, alpha); // Yellow color for the light flash
      noStroke();
      ellipse(position.x, position.y, blinkSize, blinkSize);
    }
  }

  PVector align(ArrayList<Boid> boids) {
    float perceptionRadius = 50;
    PVector steering = new PVector();
    int total = 0;
    for (Boid other : boids) {
      float d = PVector.dist(position, other.position);
      if (other != this && d < perceptionRadius) {
        steering.add(other.velocity);
        total++;
      }
    }
    if (total > 0) {
      steering.div(total);
      steering.setMag(maxSpeed);
      steering.sub(velocity);
      steering.limit(maxForce);
    }
    return steering;
  }

  PVector cohere(ArrayList<Boid> boids) {
    float perceptionRadius = 50;
    PVector steering = new PVector();
    int total = 0;
    for (Boid other : boids) {
      float d = PVector.dist(position, other.position);
      if (other != this && d < perceptionRadius) {
        steering.add(other.position); // Add position instead of velocity
        total++;
      }
    }
    if (total > 0) {
      steering.div(total); // Average position
      steering.sub(position); // Desired vector is the difference between average and current
      steering.setMag(maxSpeed);
      steering.sub(velocity);
      steering.limit(maxForce);
    }
    return steering;
  }


  PVector separate(ArrayList<Boid> boids) {
    float perceptionRadius = 25;
    PVector steering = new PVector();
    int total = 0;
    for (Boid other : boids) {
      float d = PVector.dist(position, other.position);
      if (other != this && d < perceptionRadius) {
        PVector diff = PVector.sub(position, other.position);
        diff.div(d); // Weight by distance
        steering.add(diff);
        total++;
      }
    }
    if (total > 0) {
      steering.div(total);
      steering.setMag(maxSpeed);
      steering.sub(velocity);
      steering.limit(maxForce);
    }
    return steering;
  }
}
