// ==========================================
// MODEL & HIERARKI KENDARAAN 3D (ANGGOTA 1)
// ==========================================
PShape carBody;     // Grup badan mobil: chassis + kabin + lampu depan
PShape wheelShape;  // Satu model roda (dipakai ulang untuk 4 roda)

final float WHEEL_RADIUS = 20;  // Jari-jari roda (sesuai perhitungan putaran di ControlsHUD)
final float WHEEL_WIDTH = 12;   // Lebar roda
final float WHEEL_X = 36;       // Jarak roda ke tengah mobil (sumbu X)
final float WHEEL_Y = 5;        // Posisi roda terhadap pusat badan (Y positif ke bawah)
final float WHEEL_Z = 30;       // Jarak roda ke tengah mobil (sumbu Z)

void initVehicle() {
  carBody = createShape(GROUP);

  // Komponen 1: Chassis (badan bawah)
  PShape chassis = createShape(BOX, 110, 30, 55);
  chassis.setFill(color(220, 50, 50));
  chassis.setStroke(color(0));
  carBody.addChild(chassis);

  // Komponen 2: Kabin / atap (di atas chassis, sedikit ke belakang)
  PShape cabin = createShape(BOX, 55, 25, 48);
  cabin.setFill(color(180, 215, 240));
  cabin.setStroke(color(0));
  cabin.translate(-10, -27, 0);
  carBody.addChild(cabin);

  // Komponen 3: Dua lampu depan (kiri & kanan)
  for (int i = -1; i <= 1; i += 2) {
    PShape lamp = createShape(BOX, 4, 8, 10);
    lamp.setFill(color(255, 240, 150));
    lamp.setStroke(false);
    lamp.translate(55, -2, i * 18);
    carBody.addChild(lamp);
  }

  wheelShape = buatRoda();
}

// Membuat roda: ban silinder (sumbu Z) + pelek dengan palang agar putaran terlihat
PShape buatRoda() {
  PShape roda = createShape(GROUP);
  int sisi = 20;

  // Ban (selimut silinder)
  PShape ban = createShape();
  ban.beginShape(QUAD_STRIP);
  ban.fill(30);
  ban.noStroke();
  for (int i = 0; i <= sisi; i++) {
    float a = TWO_PI * i / sisi;
    float x = cos(a) * WHEEL_RADIUS;
    float y = sin(a) * WHEEL_RADIUS;
    ban.normal(cos(a), sin(a), 0);
    ban.vertex(x, y, -WHEEL_WIDTH / 2);
    ban.vertex(x, y, WHEEL_WIDTH / 2);
  }
  ban.endShape();
  roda.addChild(ban);

  // Tutup ban sisi depan & belakang
  for (int s = -1; s <= 1; s += 2) {
    PShape tutup = createShape();
    tutup.beginShape(TRIANGLE_FAN);
    tutup.fill(60);
    tutup.noStroke();
    tutup.normal(0, 0, s);
    tutup.vertex(0, 0, s * WHEEL_WIDTH / 2);
    for (int i = 0; i <= sisi; i++) {
      float a = TWO_PI * i / sisi;
      tutup.vertex(cos(a) * WHEEL_RADIUS, sin(a) * WHEEL_RADIUS, s * WHEEL_WIDTH / 2);
    }
    tutup.endShape();
    roda.addChild(tutup);
  }

  // Palang pelek (menonjol sedikit agar terlihat berputar)
  PShape palang = createShape(BOX, WHEEL_RADIUS * 1.5, 4, WHEEL_WIDTH + 1);
  palang.setFill(color(200));
  palang.setStroke(false);
  roda.addChild(palang);

  return roda;
}

void renderVehicle() {
  // Ambil ketinggian tanah & sudut tanjakan dari Terrain.pde
  float groundY = getGroundY(carX);
  float slopeAngle = getSlopeAngle(carX);

  pushMatrix();
  // Posisikan mobil tepat di atas permukaan lintasan dan miringkan sesuai lereng
  translate(carX, groundY - 25, 0);
  rotateZ(slopeAngle);

  // Badan mobil (induk hierarki)
  shape(carBody);

  // Empat roda sebagai anak hierarki: ikut miring bersama badan,
  // lalu berputar sendiri sesuai wheelAngle (dari kecepatan linear)
  for (int sx = -1; sx <= 1; sx += 2) {
    for (int sz = -1; sz <= 1; sz += 2) {
      pushMatrix();
      translate(sx * WHEEL_X, WHEEL_Y, sz * WHEEL_Z);
      rotateZ(wheelAngle);
      shape(wheelShape);
      popMatrix();
    }
  }

  popMatrix();
}
