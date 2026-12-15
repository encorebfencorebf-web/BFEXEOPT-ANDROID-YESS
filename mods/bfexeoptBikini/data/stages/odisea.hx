// alpha cahaya lucecitas (0.2 = lebih transparan, 0.3 = sedikit lebih terang)
var alphaCahaya:Float = 0.3;

// geser beberapa objek sekaligus ke atas/bawah
function geserY(daftar:Array, jarak:Float, durasi:Float, ease) {
    for (o in daftar)
        FlxTween.tween(o, {y: o.y + jarak}, durasi, {ease: ease});
}

// sembunyikan objek (alpha 0 + visible false supaya tidak digambar)
function sembunyi(o) {
    o.alpha = 0;
    o.visible = false;
}

// tampilkan objek
function tampil(o) {
    o.visible = true;
    o.alpha = 1;
}

function postCreate() {
    camZooming = true;

    // alpha 0.01 sengaja dipertahankan supaya tekstur sudah ter-load
    // sebelum dipakai (mencegah lag kecil saat pertama muncul)
    CORTINAS.playAnim("abrir", true);
    CORTINAS.alpha = 0.01;

    blackOverlay = new FlxSprite();
    blackOverlay.makeGraphic(1, 1, FlxColor.BLACK);
    blackOverlay.scale.set(1280, 720);
    blackOverlay.updateHitbox();
    blackOverlay.antialiasing = false;
    blackOverlay.scrollFactor.set(0, 0);
    blackOverlay.alpha = 1;
    blackOverlay.cameras = [camHUD];
    add(blackOverlay);

    lucecitas.alpha = alphaCahaya;
    lucecitas.y -= 1700;

    CHEZZAR.playAnim("MUERTO", true);

    bolasangel.y -= 2000;

    PUBLICO2.alpha = 0.01;

    PUBLICO1.y += 500;
    PUBLICO2.y += 500;
    sillaspublico.y += 500;
}

function onSongStart() {
    if (blackOverlay != null) {
        remove(blackOverlay);
        blackOverlay.destroy();
        blackOverlay = null;
    }
}

function stepHit(curStep:Int) {
    switch (curStep) {
        case 512:
            FlxTween.tween(elmejor, {alpha: 1}, 0.8);

        case 530:
            FlxTween.tween(lucecitas, {y: lucecitas.y + 1700}, 1.3, {ease: FlxEase.quadInOut});

        case 588:
            bolaspelota.playAnim("caer", true);
            tampil(bolaspelota);
            FlxTween.tween(lucecitas, {x: lucecitas.x + 2300, y: lucecitas.y + 100}, 1, {ease: FlxEase.quintInOut});

        case 608:
            FlxTween.tween(lucecitas, {x: lucecitas.x - 1350, y: lucecitas.y - 50}, 1, {ease: FlxEase.quintInOut});

        case 648:
            sembunyi(lucecitas);
            sembunyi(elmejor);

        case 920:
            CORTINAS.alpha = 1;
            CORTINAS.playAnim("cerrar", true);
            PUBLICO1.playAnim("anim", true);
            geserY([PUBLICO1, sillaspublico], -1510, 1, FlxEase.quintOut);

        case 1000:
            sembunyi(teatrofondo1);
            tampil(teatrofondoacto2);
            sembunyi(bolaspelota);

        case 1036:
            CORTINAS.playAnim("abrir", true);

        case 1041:
            CORTINAS.alpha = 0.01;

        case 1044:
            geserY([PUBLICO1, sillaspublico], 1510, 1, FlxEase.quintIn);

        case 1719:
            sembunyi(teatrofondoacto2);
            tampil(teatrofondoacto3);
            tampil(elmejor);
            sembunyi(focos1);
            tampil(focosacto3);
            sembunyi(PUBLICO1);
            tampil(PUBLICO2);

        case 1784:
            FlxTween.tween(elmejor, {alpha: 0}, 0.8);

        case 1902:
            FlxTween.tween(bolasangel, {y: bolasangel.y + 2000}, 1, {ease: FlxEase.quadInOut});

        case 1916:
            bolasangel.playAnim("TODAENTERA", true);

        case 2152:
            CORTINAS.alpha = 1;
            CORTINAS.playAnim("cerrar", true);
            geserY([PUBLICO2, sillaspublico], -1510, 1, FlxEase.quintOut);

        case 2166:
            PUBLICO2.playAnim("anim", true);

        case 2760:
            saveSongScore();

        case 2768:
            FlxG.switchState(new ModState("AfterOdiseaState"));
    }
}