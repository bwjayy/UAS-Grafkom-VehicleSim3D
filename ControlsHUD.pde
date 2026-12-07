boolean cameraPressed = false;
boolean resetPressed = false;

void updateSimulation(float dt) {
  float acceleration = 450.0;
  float maxSpeed = 500.0;

  if (gasPressed && fuel > 0) {
    carSpeed = min(carSpeed + acceleration * dt, maxSpeed);
    fuel = max(0, fuel - 4.0 * dt);
  } else if (brakePressed && fuel > 0) {
    carSpeed = max(carSpeed - acceleration * dt, -maxSpeed * 0.5);
    fuel = max(0, fuel - 2.0 * dt);
  } else {
    // Perlambatan saat pedal dilepas atau bensin habis
    carSpeed *= pow(0.25, dt);
    if (abs(carSpeed) < 2) {
      carSpeed = 0;
    }
  }

  float dx = carSpeed * dt;
  carX += dx;
  distanceTraveled = max(distanceTraveled, carX * 0.05);
  wheelAngle += dx / 20.0;
}

void renderHUD() {
  hint(DISABLE_DEPTH_TEST);
  camera();
  noLights();
  pushStyle();

  drawTelemetryPanel();
  drawStatusPanel();
  drawControlBar();

  popStyle();
  hint(ENABLE_DEPTH_TEST);
}

void drawTelemetryPanel() {
  noStroke();
  fill(18, 22, 28, 220);
  rect(16, 16, 276, 134);

  textAlign(LEFT);
  fill(255);
  textSize(15);

  String speedText = nf(abs(carSpeed) * 0.2, 1, 1) + " km/h";
  if (carSpeed < -1) {
    speedText += " (Mundur)";
  }
  text("Kecepatan : " + speedText, 30, 42);
  text("Jarak     : " + nf(distanceTraveled, 1, 1) + " m", 30, 66);

  String fuelStatus = "";
  if (fuel <= 0) {
    fuelStatus = " (HABIS)";
  }

  if (fuel <= 20) {
    fill(255, 138, 138);
  } else {
    fill(255);
  }
  text("Bensin    : " + nf(fuel, 1, 0) + "%" + fuelStatus, 30, 90);

  // Bar bensin
  fill(34, 41, 52);
  rect(30, 102, 248, 14);

  float fuelWidth = map(constrain(fuel, 0, 100), 0, 100, 0, 248);
  if (fuel > 50) {
    fill(74, 222, 128);
  } else if (fuel > 20) {
    fill(250, 204, 21);
  } else {
    fill(255, 107, 107);
  }
  if (fuelWidth > 0) {
    rect(30, 102, fuelWidth, 14);
  }

  fill(214, 220, 229);
  textSize(12);
  if (fuel <= 0) {
    text("Bensin habis. Tekan R untuk isi ulang.", 30, 136);
  } else {
    text("Gunakan tombol keyboard di bawah.", 30, 136);
  }
}

void drawStatusPanel() {
  noStroke();
  fill(18, 22, 28, 220);
  rect(width - 196, 16, 180, 60);

  textAlign(LEFT);
  fill(255);
  textSize(14);
  text("FPS    : " + nf(frameRate, 1, 1), width - 182, 40);
  text("Lampu  : " + (headLightOn ? "ON" : "OFF"), width - 182, 60);
}

void drawControlBar() {
  float y = height - 60;
  float h = 44;
  boolean canDrive = fuel > 0;
  String lightLabel = "[L] Lampu: " + (headLightOn ? "ON" : "OFF");
  String camLabel = "[C] Kamera: " + getCameraLabel();

  drawControlItem(16, y, 104, h, "[A] Rem", brakePressed && canDrive, canDrive);
  drawControlItem(128, y, 104, h, "[D] Gas", gasPressed && canDrive, canDrive);
  drawControlItem(240, y, 152, h, lightLabel, headLightOn, true);
  drawControlItem(400, y, 208, h, camLabel, cameraPressed, true);
  drawControlItem(616, y, 104, h, "[R] Reset", resetPressed, true);
}

void drawControlItem(float x, float y, float w, float h, String label, boolean active, boolean enabled) {
  if (!enabled) {
    fill(34, 41, 52, 210);
    noStroke();
  } else if (active) {
    fill(245, 166, 35);
    noStroke();
  } else {
    fill(34, 41, 52, 225);
    noStroke();
  }
  rect(x, y, w, h);

  if (!enabled) {
    fill(176, 186, 201);
  } else if (active) {
    fill(18, 22, 28);
  } else {
    fill(255);
  }

  textAlign(CENTER);
  textSize(13);
  text(label, x + w * 0.5, y + h * 0.5 + 5);
}

String getCameraLabel() {
  if (cameraMode == 1) {
    return "Samping";
  } else if (cameraMode == 2) {
    return "Atas";
  }
  return "Belakang";
}

void keyPressed() {
  if (key == 'd' || key == 'D' || (key == CODED && keyCode == RIGHT)) {
    gasPressed = true;
  }
  if (key == 'a' || key == 'A' || (key == CODED && keyCode == LEFT)) {
    brakePressed = true;
  }
  if (key == 'l' || key == 'L') {
    headLightOn = !headLightOn;
  }
  if (key == 'c' || key == 'C') {
    cameraPressed = true;
    cameraMode = (cameraMode + 1) % NUM_CAMERA_MODES;
  }
  if (key == 'r' || key == 'R') {
    resetPressed = true;
    resetSimulation();
  }
}

void keyReleased() {
  if (key == 'd' || key == 'D' || (key == CODED && keyCode == RIGHT)) {
    gasPressed = false;
  }
  if (key == 'a' || key == 'A' || (key == CODED && keyCode == LEFT)) {
    brakePressed = false;
  }
  if (key == 'c' || key == 'C') {
    cameraPressed = false;
  }
  if (key == 'r' || key == 'R') {
    resetPressed = false;
  }
}

void resetSimulation() {
  carX = 0;
  carSpeed = 0;
  wheelAngle = 0;
  distanceTraveled = 0;
  fuel = 100.0;
  gasPressed = false;
  brakePressed = false;
  resetCamera();
}