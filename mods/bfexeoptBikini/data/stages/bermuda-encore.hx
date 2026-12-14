var red;

// seberapa jauh kamera naik (dalam piksel); makin besar makin tinggi
var NAIK = 4940;
// lama kamera bergerak naik/turun (detik)
var DURASI_KAMERA = 2;

// offset kamera, di-tween lalu ditambahkan ke posisi kamera setiap frame
var camOff = {y: 0.0};

function postCreate()
{
    camZooming = true;

    red = new FlxSprite().makeGraphic(1, 1, 0xFFFF0000);
    red.scale.set(1280 * 5, 720 * 5);
    red.updateHitbox();
    red.screenCenter();
    red.scrollFactor.set(0, 0);
    red.cameras = [camGame];
    insert(0, red);

    for (s in [suelo2, suelo3, suelo4])
        s.y += 1700;
}

// dipanggil engine setiap kali kamera menentukan posisi tujuan
function onCameraMove(e)
{
    e.position.y += camOff.y;
}

function stepHit(curStep:Int)
{
    switch (curStep)
    {
        case 512:
            guater_house.visible = false;

        case 521:
            for (strum in playerStrums.members)
                if (strum != null) strum.alpha = 1;
            for (strum in cpuStrums.members)
                if (strum != null) strum.alpha = 1;
            for (strumLine in strumLines)
                for (note in strumLine.notes)
                    note.alpha = 1;

        case 775:
            FlxTween.tween(suelo2, {y: suelo2.y - 1700}, 3,   {ease: FlxEase.quintOut});
            FlxTween.tween(suelo3, {y: suelo3.y - 1700}, 3.2, {ease: FlxEase.quintOut});
            FlxTween.tween(suelo4, {y: suelo4.y - 1700}, 3.4, {ease: FlxEase.quintOut});

        case 1410:
            // kamera naik ke atas
            FlxTween.cancelTweensOf(camOff);
            FlxTween.tween(camOff, {y: -NAIK}, DURASI_KAMERA, {ease: FlxEase.quadInOut});

        case 1440:
            for (s in [suelo1, suelo2, suelo3, suelo4, cielo])
                s.visible = false;
            blancura.alpha = 1;

        case 1580:
            // kamera turun kembali ke posisi normal
            FlxTween.cancelTweensOf(camOff);
            FlxTween.tween(camOff, {y: 0}, DURASI_KAMERA, {ease: FlxEase.quadInOut});

        case 1968:
            for (s in [blancura, retro_suelo, carretera, retro_edificio1, retro_edificio2, cielo_ciudad, retrocrowd, nubes])
                s.visible = false;

        case 2224:
            for (s in [cheer, cheer2, cheer3, cheer4, cheer5, cheer6])
                s.alpha = 1;
    }
}