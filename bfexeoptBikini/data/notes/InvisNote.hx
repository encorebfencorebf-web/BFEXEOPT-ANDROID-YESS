function onPostNoteCreation(event) {
    if (event.noteType == "InvisNote") {
        event.note.alpha = 0;
        event.note.visible = false;
    }
}
