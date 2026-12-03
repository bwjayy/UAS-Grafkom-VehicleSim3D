void initVehicle() {
  // TODO Anggota 1: Inisialisasi PShape GROUP atau loadShape("mobil.obj") di sini
}

void renderVehicle() {
  // Ambil ketinggian tanah & sudut tanjakan dari Terrain.pde milik Anggota 2
  float groundY = getGroundY(carX);
  float slopeAngle = getSlopeAngle(carX);

  pushMatrix();
  // Posisikan mobil tepat di atas permukaan lintasan dan miringkan sesuai lereng
  translate(carX, groundY - 25, 0);
  rotateZ(slopeAngle);

  // --- DUMMY VISUAL SEMENTARA (Ganti dengan hierarki badan + kabin + 4 roda) ---
  fill(220, 50, 50);
  stroke(0);
  box(110, 40, 55);
  // ---------------------------------------------------------------------------

  popMatrix();
}