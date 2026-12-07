final int   NUM_CAMERA_MODES = 3;
final float ROAD_HALF_WIDTH  = 150;
final float DAY_CYCLE_LENGTH = 6000;
final float CAM_SMOOTHING    = 0.08;

float camX, camY, camZ;
float lookX, lookY, lookZ;
boolean camInitialized = false;
float dayFactor = 1;


void setupLighting() {
  sphereDetail(12);
  camInitialized = false;
}

// Panggil saat mobil di-reset (tombol R) agar kamera langsung pindah
void resetCamera() {
  camInitialized = false;
}


void drawSky() {
  float c = 0.5 + 0.5 * cos(TWO_PI * carX / DAY_CYCLE_LENGTH);
  dayFactor = 0.15 + 0.85 * c;

  color night = color(8, 12, 35);
  color day   = color(135, 200, 240);
  background(lerpColor(night, day, dayFactor));
}


void applyCamera() {
  float gy = getGroundY(carX);
  float push = constrain(abs(carSpeed) * 0.2, 0, 120);

  int mode = ((cameraMode % NUM_CAMERA_MODES) + NUM_CAMERA_MODES) % NUM_CAMERA_MODES;

  float px, py, pz;
  float tx, ty, tz;

  switch (mode) {
  case 1: // samping
    px = carX + 80;
    py = gy - 120;
    pz = 650 + push;
    tx = carX + 80;
    ty = gy - 50;
    tz = 0;
    break;
  case 2: // dari atas
    px = carX - 100;
    py = gy - 650;
    pz = 220;
    tx = carX + 150;
    ty = gy;
    tz = 0;
    break;
  default:
    px = carX - 320 - push;
    py = gy - 170;
    pz = 380;
    tx = carX + 120;
    ty = gy - 40;
    tz = 0;
    break;
  }

  if (!camInitialized) {
    camX = px;  camY = py;  camZ = pz;
    lookX = tx; lookY = ty; lookZ = tz;
    camInitialized = true;
  } else {
    camX  = lerp(camX,  px, CAM_SMOOTHING);
    camY  = lerp(camY,  py, CAM_SMOOTHING);
    camZ  = lerp(camZ,  pz, CAM_SMOOTHING);
    lookX = lerp(lookX, tx, CAM_SMOOTHING);
    lookY = lerp(lookY, ty, CAM_SMOOTHING);
    lookZ = lerp(lookZ, tz, CAM_SMOOTHING);
  }

  perspective(PI / 3.0, (float) width / height, 5, 8000);
  camera(camX, camY, camZ, lookX, lookY, lookZ, 0, 1, 0);
}


void applyLights() {
  float amb = lerp(45, 110, dayFactor);
  ambientLight(amb, amb, amb * 1.1);

  float sunPower = lerp(40, 230, dayFactor);
  directionalLight(sunPower, sunPower * 0.95, sunPower * 0.8, -0.4, 0.8, -0.5);

  if (headLightOn) {
    float a  = getSlopeAngle(carX);
    float hx = carX + 60;
    float hy = getGroundY(hx) - 35;

    float dx = cos(a);
    float dy = sin(a) + 0.15;

    lightFalloff(1.0, 0.0008, 0.0);
    spotLight(255, 245, 210, hx, hy, -22, dx, dy, 0, PI / 4, 15);
    spotLight(255, 245, 210, hx, hy,  22, dx, dy, 0, PI / 4, 15);
    lightFalloff(1.0, 0.0, 0.0); // kembalikan ke default
  }
}


void setMaterialShiny() {
  specular(255);
  shininess(40);
}

void setMaterialMatte() {
  specular(0);
  shininess(1);
}


void drawEnvironment() {
  pushStyle();
  noStroke();

  float spacing = 220;
  int first = floor((carX - 1200) / spacing);
  int last  = floor((carX + 2000) / spacing);

  for (int i = first; i <= last; i++) {
    float jitter = envHash(i + 13) * 80;
    float x = i * spacing + jitter;
    float side = (envHash(i + 977) < 0.5) ? -1 : 1;
    float z = side * (ROAD_HALF_WIDTH + 40 + envHash(i + 4421) * 160);
    float gy = getGroundY(x);

    if (i % 5 == 0) {
      drawLampPost(x, gy, side * (ROAD_HALF_WIDTH + 15), side);
    } else if (envHash(i + 4421) < 0.25) {
      drawRock(x, gy, z, 14 + envHash(i) * 16);
    } else {
      drawTree(x, gy, z, 0.8 + envHash(i) * 0.7);
    }
  }

  drawSkyBody();
  popStyle();
}

void drawTree(float x, float gy, float z, float s) {
  pushMatrix();
  translate(x, gy, z);
  scale(s);
  setMaterialMatte();

  fill(110, 70, 35);
  pushMatrix();
  translate(0, -30, 0);
  box(12, 60, 12);
  popMatrix();

  fill(40, 130, 55);
  pushMatrix();
  translate(0, -80, 0);
  sphere(34);
  popMatrix();

  popMatrix();
}

void drawRock(float x, float gy, float z, float r) {
  pushMatrix();
  translate(x, gy - r * 0.3, z);
  scale(1, 0.6, 1);
  setMaterialMatte();
  fill(120, 120, 125);
  sphere(r);
  popMatrix();
}

void drawLampPost(float x, float gy, float z, float side) {
  pushMatrix();
  translate(x, gy, z);
  setMaterialMatte();

  fill(70);
  pushMatrix();
  translate(0, -60, 0);
  box(6, 120, 6);
  popMatrix();

  fill(70);
  pushMatrix();
  translate(0, -120, -side * 15);
  box(6, 6, 30);
  popMatrix();

  pushMatrix();
  translate(0, -116, -side * 30);
  if (dayFactor < 0.5) {
    fill(0);
    emissive(255, 230, 160);
  } else {
    fill(200, 200, 190);
  }
  sphere(8);
  emissive(0);
  popMatrix();

  popMatrix();
}

void drawSkyBody() {
  float gy = getGroundY(carX);
  pushMatrix();
  translate(carX + 1800, gy - 900, -1500);
  setMaterialMatte();
  fill(0);
  if (dayFactor > 0.5) {
    emissive(255, 230, 150);
  } else {
    emissive(210, 220, 240);   
  }
  sphere(120);
  emissive(0);
  popMatrix();
}

float envHash(int n) {
  float v = sin(n * 12.9898) * 43758.5453;
  return abs(v - floor(v));
}
