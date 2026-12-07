// Input dipisah agar keyboard dan mouse tidak saling menimpa state pedal.
boolean keyGas = false;
boolean keyBrake = false;
boolean mouseGas = false;
boolean mouseBrake = false;

// Posisi dan ukuran tombol HUD bagian bawah.
float btnY = 540;
float btnH = 44;
float btnBrakeX = 16;
float btnBrakeW = 104;
float btnGasX = 128;
float btnGasW = 104;
float btnLightX = 240;
float btnLightW = 152;
float btnCamX = 400;
float btnCamW = 208;
float btnResetX = 616;
float btnResetW = 104;

void updateSimulation(float dt) {
  gasPressed = keyGas || mouseGas;
  brakePressed = keyBrake || mouseBrake;

  float acceleration = 450.0;
  float maxSpeed = 500.0;

  if (gasPressed && fuel > 0) {
    carSpeed = min(carSpeed + acceleration * dt, maxSpeed);
    fuel = max(0, fuel - 4.0 * dt);
  } else if (brakePressed && fuel > 0) {
    carSpeed = max(carSpeed - acceleration * dt, -maxSpeed * 0.5);
    fuel = max(0, fuel - 2.0 * dt);
  } else {
    // Perlambatan alami saat pedal dilepas atau bensin habis.
    carSpeed *= pow(0.25, dt);
    if (abs(carSpeed) < 2) {
      carSpeed = 0;
    }
  }

  float dx = carSpeed * dt;
  carX += dx;
  distanceTraveled += abs(dx) * 0.05;
  // 20.0 adalah asumsi jari-jari roda dalam pixel.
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
  rect(16, 16, 276, 134, 8);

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
  } else if (fuel <= 20) {
    fuelStatus = " (RENDAH)";
  }

  if (fuel <= 20) {
    fill(255, 138, 138);
  } else {
    fill(255);
  }
  text("Bensin    : " + nf(fuel, 1, 0) + "%" + fuelStatus, 30, 90);

  // Bar bensin memakai warna trek gelap agar kontras indikator tetap jelas.
  fill(34, 41, 52);
  rect(30, 102, 248, 14, 4);

  float fuelWidth = map(constrain(fuel, 0, 100), 0, 100, 0, 248);
  if (fuel <= 20) {
    fill(255, 138, 138);
  } else {
    fill(245, 166, 35);
  }
  if (fuelWidth > 0) {
    rect(30, 102, fuelWidth, 14, 4);
  }

  fill(214, 220, 229);
  textSize(12);
  if (fuel <= 0) {
    text("Bensin habis. Tekan R untuk isi ulang.", 30, 136);
  } else {
    text("Gunakan keyboard atau klik tombol bawah.", 30, 136);
  }
}

void drawStatusPanel() {
  noStroke();
  fill(18, 22, 28, 220);
  rect(width - 196, 16, 180, 74, 8);

  textAlign(LEFT);
  fill(255);
  textSize(14);
  text("FPS    : " + nf(frameRate, 1, 1), width - 182, 40);
  text("Lampu  : " + (headLightOn ? "ON" : "OFF"), width - 182, 60);

  text("Kamera : " + getCameraLabel(), width - 182, 80);
}

void drawControlBar() {
  btnY = height - 60;
  boolean canDrive = fuel > 0;
  String lightLabel = "[L] Lampu: " + (headLightOn ? "ON" : "OFF");
  String camLabel = "[C] Kamera: " + getCameraLabel();

  drawHudButton(btnBrakeX, btnY, btnBrakeW, btnH, "[A] Rem", brakePressed && canDrive, canDrive);
  drawHudButton(btnGasX, btnY, btnGasW, btnH, "[D] Gas", gasPressed && canDrive, canDrive);
  drawHudButton(btnLightX, btnY, btnLightW, btnH, lightLabel, headLightOn, true);
  drawHudButton(btnCamX, btnY, btnCamW, btnH, camLabel, false, true);
  drawHudButton(btnResetX, btnY, btnResetW, btnH, "[R] Reset", false, true);

  boolean overAnyEnabled =
    (canDrive && isMouseOver(btnBrakeX, btnY, btnBrakeW, btnH)) ||
    (canDrive && isMouseOver(btnGasX, btnY, btnGasW, btnH)) ||
    isMouseOver(btnLightX, btnY, btnLightW, btnH) ||
    isMouseOver(btnCamX, btnY, btnCamW, btnH) ||
    isMouseOver(btnResetX, btnY, btnResetW, btnH);

  if (overAnyEnabled) {
    cursor(HAND);
  } else {
    cursor(ARROW);
  }
}

void drawHudButton(float x, float y, float w, float h, String label, boolean active, boolean enabled) {
  boolean hovered = isMouseOver(x, y, w, h);

  strokeWeight(1.5);
  if (!enabled) {
    fill(34, 41, 52, 210);
    stroke(90, 100, 115);
  } else if (active) {
    fill(245, 166, 35);
    stroke(255, 224, 160);
  } else if (hovered) {
    fill(50, 60, 74, 235);
    stroke(214, 220, 229);
  } else {
    fill(34, 41, 52, 225);
    stroke(125, 140, 160);
  }
  rect(x, y, w, h, 6);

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

boolean isMouseOver(float x, float y, float w, float h) {
  return mouseX >= x && mouseX <= x + w && mouseY >= y && mouseY <= y + h;
}

void keyPressed() {
  if (key == 'd' || key == 'D' || (key == CODED && keyCode == RIGHT)) {
    keyGas = true;
  }
  if (key == 'a' || key == 'A' || (key == CODED && keyCode == LEFT)) {
    keyBrake = true;
  }
  if (key == 'l' || key == 'L') {
    headLightOn = !headLightOn;
  }
  if (key == 'c' || key == 'C') {
    cameraMode = (cameraMode + 1) % NUM_CAMERA_MODES;
  }
  if (key == 'r' || key == 'R') {
    resetSimulation();
  }
}

void keyReleased() {
  if (key == 'd' || key == 'D' || (key == CODED && keyCode == RIGHT)) {
    keyGas = false;
  }
  if (key == 'a' || key == 'A' || (key == CODED && keyCode == LEFT)) {
    keyBrake = false;
  }
}

void mousePressed() {
  if (mouseButton != LEFT) {
    return;
  }

  btnY = height - 60;
  if (fuel > 0 && isMouseOver(btnBrakeX, btnY, btnBrakeW, btnH)) {
    mouseBrake = true;
  } else if (fuel > 0 && isMouseOver(btnGasX, btnY, btnGasW, btnH)) {
    mouseGas = true;
  } else if (isMouseOver(btnLightX, btnY, btnLightW, btnH)) {
    headLightOn = !headLightOn;
  } else if (isMouseOver(btnCamX, btnY, btnCamW, btnH)) {
    cameraMode = (cameraMode + 1) % NUM_CAMERA_MODES;
  } else if (isMouseOver(btnResetX, btnY, btnResetW, btnH)) {
    resetSimulation();
  }
}

void mouseReleased() {
  mouseGas = false;
  mouseBrake = false;
}

void resetSimulation() {
  carX = 0;
  carSpeed = 0;
  wheelAngle = 0;
  distanceTraveled = 0;
  fuel = 100.0;
  keyGas = false;
  keyBrake = false;
  mouseGas = false;
  mouseBrake = false;
  gasPressed = false;
  brakePressed = false;
  resetCamera();
}
