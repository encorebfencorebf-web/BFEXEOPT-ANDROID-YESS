// Script by bctix (Modificado para Subtítulos Instantáneos)
import flixel.text.FlxTextBorderStyle;
import flixel.text.FlxText.FlxTextAlign;

var lyricsConfig = {
    xOffset: 0,
    yOffset: 0,
    color: FlxColor.WHITE,
    borderColor: FlxColor.BLACK,
    font: "Roboto-Regular",
    size: 34,
    borderSize: 2
}

var subText:FlxText;
var fontPath:String;
var styleDirty:Bool = true;

function create()
{
    fontPath = resolveFont(lyricsConfig.font);

    // Satu objek teks dipakai ulang, tidak dibuat/dihancurkan tiap subtitle
    subText = new FlxText(0, 550);
    subText.active = false;
    subText.moves = false;
    subText.visible = false;
    subText.cameras = [camHUD];
    add(subText);
}

function onEvent(eventEvent) {
    if (eventEvent.event.name != "Subtitles") return;
    var params:Array = eventEvent.event.params;

    switch (params[0]) {
        case "Add Text":
            addText(params[1]);

        case "Force remove all text":
            killText();

        case "Set Color":
            lyricsConfig.color = params[2];
            styleDirty = true;

        case "Set Border Color":
            lyricsConfig.borderColor = params[2];
            styleDirty = true;

        case "Set Font":
            lyricsConfig.font = params[1];
            fontPath = resolveFont(params[1]);  // Assets.exists hanya dipanggil saat font diganti
            styleDirty = true;

        case "Set Size":
            lyricsConfig.size = params[1];
            styleDirty = true;

        case "Change text offset":
            var parts = Std.string(params[1]).split(",");
            lyricsConfig.xOffset = Std.int(Std.parseFloat(parts[0]));
            lyricsConfig.yOffset = Std.int(Std.parseFloat(parts[1]));
    }
}

function addText(setText)
{
    // Style hanya diterapkan ulang kalau ada yang berubah
    if (styleDirty) {
        subText.setFormat(fontPath, lyricsConfig.size, lyricsConfig.color, FlxTextAlign.CENTER, FlxTextBorderStyle.OUTLINE, lyricsConfig.borderColor);
        subText.borderSize = lyricsConfig.borderSize;
        styleDirty = false;
    }

    subText.text = setText;
    subText.screenCenter(FlxAxes.X);
    subText.x += lyricsConfig.xOffset;
    subText.y = 550 + lyricsConfig.yOffset;
    subText.visible = true;
}

function killText()
{
    subText.visible = false;
}

function resolveFont(name:String):String
{
    if (StringTools.endsWith(name, ".ttf") || StringTools.endsWith(name, ".otf"))
        return Paths.font(name);

    var path = Paths.font(name);
    if (Assets.exists(path + ".ttf")) return path + ".ttf";
    if (Assets.exists(path + ".otf")) return path + ".otf";

    return Paths.font("Roboto-Regular");
}