// ==========================================
// LINTASAN BUKIT & TEKSTUR UV (ANGGOTA 2)
// ==========================================
PImage trackTexture;

float trackStepX = 25.0;        // Jarak antar titik segmen di sumbu X
float trackHalfWidth = 110.0;   // Setengah lebar lintasan di sumbu Z (total 220 px, sama seperti box dummy)
float trackDepthThick = 160.0;  // Ketebalan blok tanah ke bawah agar tidak tembus pandang dari samping/bawah
float renderBackX = 600.0;      // Jarak render ke belakang carX
float renderAheadX = 1800.0;    // Jarak render ke depan carX

float baseGroundY = 100.0;      // Baseline tinggi tanah sesuai dummy awal
float uvRepeatX = 0.008;        // Kerapatan tiling UV memanjang (sumbu X)

void initTerrain() {
  // Coba load tekstur dari folder data/ terlebih dahulu
  // trackTexture = loadImage("terrain.jpg");

  // Jika belum ada file di folder data/, buat tekstur prosedural via PGraphics
  if (trackTexture == null) {
    trackTexture = makeProceduralTrackTexture(256, 256);
  }
}

// Fungsi wajib untuk memberi tahu tinggi permukaan tanah di koordinat X tertentu
float getGroundY(float x) {
  // Kombinasi noise (naik-turun tidak beraturan) + gelombang halus
  float nMain = (noise(x * 0.0022) - 0.5) * 170.0;
  float nSub  = (noise(x * 0.0075 + 42.0) - 0.5) * 50.0;
  float wave  = sin(x * 0.0018) * 35.0;

  // Di P3D, Y makin kecil = makin ke atas (tanjakan naik)
  return baseGroundY - (nMain + nSub + wave);
}

// Fungsi wajib untuk memberi tahu sudut kemiringan tanjakan (radian)
float getSlopeAngle(float x) {
  // Mengambil selisih tinggi titik depan (x + 25) dan belakang (x - 25)
  float y1 = getGroundY(x - 25);
  float y2 = getGroundY(x + 25);
  return atan2(y2 - y1, 50.0);
}

void renderTerrain() {
  float startX = floor((carX - renderBackX) / trackStepX) * trackStepX;
  float endX   = ceil((carX + renderAheadX) / trackStepX) * trackStepX;

  pushMatrix();
  pushStyle();
  textureMode(NORMAL);
  noStroke();

  // 1. Permukaan jalan utama (QUAD_STRIP + koordinat UV)
  beginShape(QUAD_STRIP);
  if (trackTexture != null) {
    texture(trackTexture);
  }
  for (float x = startX; x <= endX; x += trackStepX) {
    float y = getGroundY(x);
    float u = x * uvRepeatX;

    vertex(x, y, -trackHalfWidth, u, 0.0);
    vertex(x, y,  trackHalfWidth, u, 1.0);
  }
  endShape();

  // 2. Dinding samping depan (-Z) agar kontur bukit terlihat tebal dari kamera samping
  beginShape(QUAD_STRIP);
  if (trackTexture != null) {
    texture(trackTexture);
  }
  for (float x = startX; x <= endX; x += trackStepX) {
    float yTop = getGroundY(x);
    float yBot = yTop + trackDepthThick;
    float u = x * uvRepeatX;

    vertex(x, yTop, -trackHalfWidth, u, 0.0);
    vertex(x, yBot, -trackHalfWidth, u, 1.0);
  }
  endShape();

  popStyle();
  popMatrix();
}

PImage makeProceduralTrackTexture(int w, int h) {
  PGraphics pg = createGraphics(w, h);
  pg.beginDraw();
  pg.background(105, 76, 48); // Warna tanah dasar

  // Strip atas menyerupai lapisan rumput/permukaan atas
  pg.noStroke();
  pg.fill(82, 148, 72);
  pg.rect(0, 0, w, h * 0.18);

  // Butiran/detail tekstur tanah agar tiling UV terlihat jelas
  for (int i = 0; i < 900; i++) {
    float px = random(w);
    float py = random(h * 0.18, h);
    float sz = random(2, 7);
    pg.fill(random(70, 140), random(50, 95), random(28, 60), 110);
    pg.ellipse(px, py, sz, sz);
  }

  pg.endDraw();
  return pg.get();
}