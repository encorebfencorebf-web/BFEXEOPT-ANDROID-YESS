var spawnedNotes:Array<FlxSprite> = [];
var noteGraphics:Array<Dynamic> = [null, null, null, null, null, null];

public var notesEffectEnabled:Bool = false;

public var bgCam = new FlxCamera();
var notesCam = new FlxCamera();

function postCreate()
{
    strumLines.members[0].onNoteUpdate.add(onNoteUpdate);

    FlxG.cameras.remove(camGame, false);
    FlxG.cameras.remove(camHUD, false);

    FlxG.cameras.add(bgCam, false);
    FlxG.cameras.add(notesCam, false);
    FlxG.cameras.add(camGame, true);
    FlxG.cameras.add(camHUD, false);

    camGame.bgColor = FlxColor.TRANSPARENT;
    bgCam.bgColor = FlxColor.TRANSPARENT;
    notesCam.bgColor = FlxColor.TRANSPARENT;

    // Kamera tambahan = satu render pass layar penuh. Matikan sampai dipakai.
    bgCam.visible = false;     // dinyalakan basement.hx di step 328, dimatikan di step 968
    notesCam.visible = false;  // hanya aktif saat efek note
}

function onNoteUpdate(e)
{
    if (!notesEffectEnabled)
        return;

    if (e.note.extra.exists("spawnedDecoration"))
        return;

    e.note.extra.set("spawnedDecoration", true);

    var randomNum = FlxG.random.int(1, 6);
    var graphicIndex = randomNum - 1;

    // Lazy graphic cache
    if (noteGraphics[graphicIndex] == null)
    {
        noteGraphics[graphicIndex] =
            Paths.image("stages/basement/notes/nota" + randomNum);
    }

    var spr = new FlxSprite();

    spr.loadGraphic(noteGraphics[graphicIndex]);

    spr.x = 3280;

    switch (e.note.noteData)
    {
        case 0: spr.y = 800;
        case 1: spr.y = 600;
        case 2: spr.y = 400;
        case 3: spr.y = 200;
    }

    spr.scale.set(1.3, 1.3);
    spr.moves = false; // digerakkan manual di update
    spr.cameras = [notesCam];

    add(spr);
    spawnedNotes.push(spr);
}

function update(elapsed:Float)
{
    // Sinkronkan kamera hanya yang sedang aktif
    var sx = camGame.scroll.x;
    var sy = camGame.scroll.y;
    var z = camGame.zoom;

    if (bgCam.visible) {
        bgCam.scroll.set(sx, sy);
        bgCam.zoom = z;
    }

    notesCam.visible = notesEffectEnabled || spawnedNotes.length > 0;
    if (notesCam.visible) {
        notesCam.scroll.set(sx, sy);
        notesCam.zoom = z;
    }

    // Gerakkan dan hapus sprite dalam satu loop
    var i = 0;

    while (i < spawnedNotes.length)
    {
        var spr = spawnedNotes[i];

        spr.x -= 2000 * elapsed;

        if (spr.x <= 200)
        {
            remove(spr);
            spr.destroy();

            // O(1) array removal
            var lastIndex = spawnedNotes.length - 1;

            spawnedNotes[i] = spawnedNotes[lastIndex];
            spawnedNotes.pop();
        }
        else
        {
            i++;
        }
    }
}
