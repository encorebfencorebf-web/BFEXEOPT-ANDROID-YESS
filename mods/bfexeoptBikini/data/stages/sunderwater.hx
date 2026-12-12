function create() {
    luz.visible = false;
    niebla.visible = false;
}

function stepHit(curStep:Int) {
    if (curStep == 304) {
        luz.visible = true;
    }

    if (curStep == 451) {
        niebla.visible = true;
    }
}
