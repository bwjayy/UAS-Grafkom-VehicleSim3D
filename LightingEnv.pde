void setupCameraAndLights() {
  float targetY = getGroundY(carX);

  // Kamera sementara mengikuti posisi carX dari samping
  // TODO Anggota 3: Percantik dengan lerp() dan tambahkan variasi sudut berdasarkan cameraMode
  camera(carX + 80, targetY - 90, 420,   // Posisi mata kamera
         carX + 80, targetY - 30, 0,     // Titik yang dilihat kamera
         0, 1, 0);                       // Arah atas dunia (Y positif ke bawah di Processing)

  // Pencahayaan default sementara
  // TODO Anggota 3: Ganti dengan ambientLight(), directionalLight(), pointLight/spotLight sorot mobil,
  // serta pengaturan material specular() dan shininess()
  lights();
}