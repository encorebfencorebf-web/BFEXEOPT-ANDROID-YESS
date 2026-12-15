// Shader holandesShader DIHAPUS (lebih ringan).
// bgCam tetap dipertahankan karena dipakai skrip lain (darkLights, shake, urutan kamera).

public var bgCam : FlxCamera;

function create(){
    bgCam = new FlxCamera();
    bgCam.bgColor = FlxColor.TRANSPARENT;

    FlxG.cameras.remove(camGame, false);
    FlxG.cameras.remove(camHUD, false);

    FlxG.cameras.add(bgCam, false);
    FlxG.cameras.add(camGame, true);
    FlxG.cameras.add(camHUD, false);
    camGame.bgColor = FlxColor.TRANSPARENT;
}

function postCreate()
{
    if (camGame.filters != null)
        bgCam.setFilters(camGame.filters.copy());
    bgCam.pixelPerfectRender = true;
}

function postUpdate(elapsed:Float)
{
    bgCam.scroll = camGame.scroll;
    bgCam.zoom = camGame.zoom;
    bgCam.zoomMultiplier = camGame.zoomMultiplier;
}

// Dibiarkan kosong supaya pemanggilan startWave() dari skrip lain tidak error.
public function startWave(){
}
