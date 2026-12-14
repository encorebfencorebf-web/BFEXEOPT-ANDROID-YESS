function create() {
    darkLights.visible = false;
    luz.visible = false;
}

function stepHit(curStep:Int) {
    if (curStep == 1808) {
        luz.visible = false;
        remove(fondoFinal);
        remove(montanaOne);
        remove(montanaTwo);
        remove(calle);
        remove(edificio);
        remove(boyfriend);
        remove(dad);

        add(fondoFinal);
        add(montanaOne);
        add(dad);
        add(montanaTwo);
        add(calle);
        add(boyfriend);
        add(edificio);

        dad.cameraOffset.y -= 90;
    }
}

function update(elapsed:Float) {
    var minZoom:Float = 0.67;
    if (curStep >= 1808 && defaultCamZoom < minZoom)
        defaultCamZoom = minZoom;
}