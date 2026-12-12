function onPostNoteCreation(event) {
    if (event.noteType == "HorrorNote" && FlxG.save.data.mech == true) {
        deleteNote(event.note);
    }
}

function onPlayerHit(event) {
    if(event.noteType == "HorrorNote" && FlxG.save.data.mech != true)
    {
        FlxG.sound.play(Paths.sound("ghost_hit"), 2);

        event.healthGain = -0.5;
    }
}

function onPlayerMiss(event) {
    if (event.noteType == "HorrorNote") {
        event.cancel(true);
    }
}