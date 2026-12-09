PImage trackTexture;

float trackStepX = 25.0;
float trackHalfWidth = 110.0;
float trackDepthThick = 160.0;  // Tebal dinding bawah agar tanah tidak tampak melayang.
float renderBackX = 1200.0;
float renderAheadX = 1800.0;

float baseGroundY = 100.0;
float uvRepeatX = 0.008;

void initTerrain() {
  // Pakai tekstur prosedural jika gambar dari folder data belum dimuat.
  // trackTexture = loadImage("terrain.jpg");

  if (trackTexture == null) {
    trackTexture = makeProceduralTrackTexture(256, 256);
  }
}

float getGroundY(float x) {
  float nMain = (noise(x * 0.0022) - 0.5) * 170.0;
  float nSub  = (noise(x * 0.0075 + 42.0) - 0.5) * 50.0;
  float wave  = sin(x * 0.0018) * 35.0;

  // Di P3D, Y makin kecil berarti makin tinggi.
  return baseGroundY - (nMain + nSub + wave);
}

float getSlopeAngle(float x) {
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

  // Tutup sisi dan bagian bawah agar lintasan menjadi massa yang utuh.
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

  beginShape(QUAD_STRIP);
  if (trackTexture != null) {
    texture(trackTexture);
  }
  for (float x = startX; x <= endX; x += trackStepX) {
    float yTop = getGroundY(x);
    float yBot = yTop + trackDepthThick;
    float u = x * uvRepeatX;

    vertex(x, yBot, trackHalfWidth, u, 1.0);
    vertex(x, yTop, trackHalfWidth, u, 0.0);
  }
  endShape();

  beginShape(QUAD_STRIP);
  if (trackTexture != null) {
    texture(trackTexture);
  }
  for (float x = startX; x <= endX; x += trackStepX) {
    float yBot = getGroundY(x) + trackDepthThick;
    float u = x * uvRepeatX;

    vertex(x, yBot, trackHalfWidth, u, 1.0);
    vertex(x, yBot, -trackHalfWidth, u, 0.0);
  }
  endShape();

  beginShape(QUADS);
  if (trackTexture != null) {
    texture(trackTexture);
  }
  float startY = getGroundY(startX);
  vertex(startX, startY, -trackHalfWidth, 0.0, 0.0);
  vertex(startX, startY, trackHalfWidth, 0.0, 1.0);
  vertex(startX, startY + trackDepthThick, trackHalfWidth, 1.0, 1.0);
  vertex(startX, startY + trackDepthThick, -trackHalfWidth, 1.0, 0.0);

  float endY = getGroundY(endX);
  vertex(endX, endY, trackHalfWidth, 0.0, 0.0);
  vertex(endX, endY, -trackHalfWidth, 0.0, 1.0);
  vertex(endX, endY + trackDepthThick, -trackHalfWidth, 1.0, 1.0);
  vertex(endX, endY + trackDepthThick, trackHalfWidth, 1.0, 0.0);
  endShape();

  popStyle();
  popMatrix();
}

PImage makeProceduralTrackTexture(int w, int h) {
  PGraphics pg = createGraphics(w, h);
  pg.beginDraw();
  pg.background(105, 76, 48);

  // Lapisan rumput di tepi atas tekstur.
  pg.noStroke();
  pg.fill(82, 148, 72);
  pg.rect(0, 0, w, h * 0.18);

  // Bintik acak agar pergerakan tiling UV terlihat saat mobil melaju.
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