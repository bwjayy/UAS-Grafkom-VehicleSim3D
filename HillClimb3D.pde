// ==========================================
// VARIABEL GLOBAL (KONTRAK ANTAR-ANGGOTA)
// ==========================================
float carX = 0;                 // Posisi horizontal mobil
float carSpeed = 0;             // Kecepatan mobil (pixel/detik)
float wheelAngle = 0;           // Sudut putar roda (radian)
float distanceTraveled = 0;     // Total jarak tempuh
float fuel = 100.0;             // Sisa bahan bakar (0 - 100%)

boolean headLightOn = true;     // Status lampu depan mobil
int cameraMode = 0;             // 0 = Kamera Belakang, 1 = Kamera Samping, 2 = Kamera Atas

// Status tombol tahan (untuk gas & rem yang mulus)
boolean gasPressed = false;
boolean brakePressed = false;

// Manajemen waktu (Delta Time)
int lastTime = 0;
float dt = 0;

void setup() {
  size(1000, 600, P3D);
  smooth(4);
  
  initTerrain();   // Memuat tekstur lintasan (Anggota 2)
  initVehicle();   // Memuat model/PShape mobil (Anggota 1)
  setupLighting(); // Menyiapkan kamera dan pencahayaan (Anggota 3)
  
  lastTime = millis();
}

void draw() {
  // 1. Hitung Delta Time (dalam detik, dibatasi maks 0.05s agar aman dari lag)
  int now = millis();
  dt = min((now - lastTime) / 1000.0, 0.05);
  lastTime = now;

  drawSky();       // Latar langit siang-malam (Anggota 3)

  // 2. Update logika simulasi & input (Anggota 4)
  updateSimulation(dt);

  // 3. Atur kamera & pencahayaan 3D (Anggota 3)
  applyCamera();
  applyLights();

  // 4. Render lintasan bukit & lingkungan (Anggota 2 & 3)
  renderTerrain();
  drawEnvironment();

  // 5. Render kendaraan 3D hierarkis (Anggota 1)
  renderVehicle();

  // 6. Render informasi antarmuka 2D di lapisan paling depan (Anggota 4)
  renderHUD();
}