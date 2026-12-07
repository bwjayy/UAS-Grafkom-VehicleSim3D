PShape carBody;
PShape wheelShape;

final float WHEEL_RADIUS = 20;  
final float WHEEL_WIDTH = 12;
final float WHEEL_X = 36;
final float WHEEL_Y = 5;        // Y positif ke bawah terhadap pusat badan.
final float WHEEL_Z = 30;

void initVehicle() {
  carBody = createShape(GROUP);

  PShape chassis = createShape(BOX, 110, 30, 55);
  chassis.setFill(color(220, 50, 50));
  chassis.setStroke(color(0));
  carBody.addChild(chassis);

  PShape cabin = createShape(BOX, 55, 25, 48);
  cabin.setFill(color(180, 215, 240));
  cabin.setStroke(color(0));
  cabin.translate(-10, -27, 0);
  carBody.addChild(cabin);

  for (int i = -1; i <= 1; i += 2) {
    PShape lamp = createShape(BOX, 4, 8, 10);
    lamp.setFill(color(255, 240, 150));
    lamp.setStroke(false);
    lamp.translate(55, -2, i * 18);
    carBody.addChild(lamp);
  }

  wheelShape = buatRoda();
}

PShape buatRoda() {
  PShape roda = createShape(GROUP);
  int sisi = 20;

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

  // Palang pelek
  PShape palang = createShape(BOX, WHEEL_RADIUS * 1.5, 4, WHEEL_WIDTH + 1);
  palang.setFill(color(200));
  palang.setStroke(false);
  roda.addChild(palang);

  return roda;
}

void renderVehicle() {
  float groundY = getGroundY(carX);
  float slopeAngle = getSlopeAngle(carX);

  pushMatrix();
  translate(carX, groundY - 25, 0);
  rotateZ(slopeAngle);

  shape(carBody);

  // Roda mewarisi kemiringan badan sebelum berputar lokal sesuai wheelAngle.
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
