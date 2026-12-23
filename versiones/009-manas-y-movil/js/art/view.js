// Vista: lienzo interno a ART.density píxeles por unidad y su escalado a la pantalla.
// El encuadre en unidades de juego (w, h) no depende de la densidad del arte.
const View = { s: 3, dpr: 1, res: 1, hud: 1, w: 480, h: 270, cv: document.getElementById('game') };
const [artC, G] = mkCanvas(960, 540), screenG = View.cv.getContext('2d');
