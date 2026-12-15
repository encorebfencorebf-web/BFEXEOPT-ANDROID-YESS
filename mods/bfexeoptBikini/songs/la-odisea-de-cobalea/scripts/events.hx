
import funkin.game.StageCharPos;
import funkin.backend.utils.WindowUtils;

function postCreate() {
    WindowUtils.winTitle = window.title = "ACT 1";
}

function stepHit(curStep:Int) {

    if (curStep == 1040)
    {
        WindowUtils.winTitle = window.title = "ACT 2";
    }

    if (curStep == 1720)
    {
        WindowUtils.winTitle = window.title = "ACT 3";
    }

    if (curStep == 2320)
    {
        WindowUtils.winTitle = window.title = "ACT 4";
    }

    if (curStep == 2760)
    {
        WindowUtils.winTitle = window.title = "BIKINI HORRORS";
    }
}

