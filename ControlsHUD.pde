void updateSimulation(float dt) {
  float acceleration = 450.0;
  float maxSpeed = 500.0;

  // Kontrol Gas & Rem (hanya aktif jika bensin masih ada)
  if (gasPressed && fuel > 0) {
    carSpeed = min(carSpeed + acceleration * dt, maxSpeed);
    fuel = max(0, fuel - 4.0 * dt); // Bensin berkurang saat digas
  } else if (brakePressed && fuel > 0) {
    carSpeed = max(carSpeed - acceleration * dt, -maxSpeed * 0.5);
    fuel = max(0, fuel - 2.0 * dt);
  } else {
    // Perlambatan alami (gesekan) saat pedal dilepas
    carSpeed *= pow(0.25, dt);
    if (abs(carSpeed) < 2) carSpeed = 0;
  }

  // Update posisi, jarak, dan sudut putaran roda berbasis delta time
  float dx = carSpeed * dt;
  carX += dx;
  distanceTraveled += abs(dx) * 0.05;
  wheelAngle += dx / 20.0; // 20.0 adalah asumsi jari-jari roda
}

void renderHUD() {
  // Matikan depth test & lampu sementara agar teks 2D menempel rata di layar depan
  hint(DISABLE_DEPTH_TEST);
  camera();
  noLights();

  fill(20, 20, 20, 180);
  noStroke();
  rect(15, 15, 290, 125, 8);

  fill(255);
  textSize(14);
  text("Kecepatan : " + nf(abs(carSpeed) * 0.2, 1, 1) + " km/h", 28, 40);
  text("Jarak     : " + nf(distanceTraveled, 1, 1) + " m", 28, 62);
  text("Bensin    : " + nf(fuel, 1, 0) + "%", 28, 84);
  text("Lampu [L] : " + (headLightOn ? "ON" : "OFF") + " | Kamera [C] : " + cameraMode, 28, 106);
  text("Kontrol   : [A/D] Gas/Rem | [R] Reset", 28, 126);

  hint(ENABLE_DEPTH_TEST);
}

void keyPressed() {
  if (key == 'd' || key == 'D' || keyCode == RIGHT) gasPressed = true;
  if (key == 'a' || key == 'A' || keyCode == LEFT)  brakePressed = true;
  if (key == 'l' || key == 'L') headLightOn = !headLightOn;
  if (key == 'c' || key == 'C') cameraMode = (cameraMode + 1) % 2;
  if (key == 'r' || key == 'R') resetSimulation();
}

void keyReleased() {
  if (key == 'd' || key == 'D' || keyCode == RIGHT) gasPressed = false;
  if (key == 'a' || key == 'A' || keyCode == LEFT)  brakePressed = false;
}

void resetSimulation() {
  carX = 0;
  carSpeed = 0;
  wheelAngle = 0;
  distanceTraveled = 0;
  fuel = 100.0;
}