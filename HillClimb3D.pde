float carX = 0;
float carSpeed = 0;             // pixel/detik
float wheelAngle = 0;           // radian
float distanceTraveled = 0;
float fuel = 100.0;             // 0 - 100%

boolean headLightOn = true;
int cameraMode = 0;             // 0 = Belakang, 1 = Samping, 2 = Atas

boolean gasPressed = false;
boolean brakePressed = false;

int lastTime = 0;
float dt = 0;

void setup() {
  size(1000, 600, P3D);
  smooth(4);
  
  initTerrain();
  initVehicle();
  setupLighting();
  
  lastTime = millis();
}

void draw() {
  // Batasi dt maks 0.05s agar posisi mobil tidak melompat saat lag.
  int now = millis();
  dt = min((now - lastTime) / 1000.0, 0.05);
  lastTime = now;

  drawSky();

  updateSimulation(dt);

  applyCamera();
  applyLights();

  renderTerrain();
  drawEnvironment();

  renderVehicle();

  renderHUD();
}