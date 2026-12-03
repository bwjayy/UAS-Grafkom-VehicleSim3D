PImage trackTexture;

void initTerrain() {
  // TODO Anggota 2: Load gambar tekstur dari folder data/ atau buat PGraphics prosedural
}

// Fungsi wajib untuk memberi tahu tinggi permukaan tanah di koordinat X tertentu
float getGroundY(float x) {
  // DUMMY SEMENTARA: Tanah masih datar di Y = 100
  // TODO Anggota 2: Ganti dengan rumus gelombang bukit, misal: 100 + sin(x * 0.005) * 80
  return 100;
}

// Fungsi wajib untuk memberi tahu sudut kemiringan tanjakan (radian)
float getSlopeAngle(float x) {
  // Mengambil selisih tinggi titik depan (x + 25) dan belakang (x - 25)
  float y1 = getGroundY(x - 25);
  float y2 = getGroundY(x + 25);
  return atan2(y2 - y1, 50.0);
}

void renderTerrain() {
  pushMatrix();
  pushStyle();
  
  // --- DUMMY VISUAL SEMENTARA (Ganti dengan beginShape(QUAD_STRIP) + textureMode(NORMAL)) ---
  fill(85, 155, 85);
  noStroke();
  translate(carX, 110, 0);
  box(2000, 20, 220);
  // -----------------------------------------------------------------------------------------
  
  popStyle();
  popMatrix();
}