
function postCreate() {
    WindowUtils.winTitle = window.title = "ardilla cabrona";
}

function stepHit(step:Int) 
{
    if (FlxG.save.data.mech == false) {
        switch (step) {
            case 752:
                WindowUtils.winTitle = window.title = "zipi y zape";
        }
    }
}

function onSongEnd() {
    WindowUtils.winTitle = window.title = "BIKINI HORRORS";
}