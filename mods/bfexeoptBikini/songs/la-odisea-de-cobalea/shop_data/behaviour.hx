import BaseFreeplay;

function onCreate(shopState, baseFree:BaseFreeplay){
    baseFree.songCutscenes.set("la-odisea-de-cobalea", "rika-era-el-impostor");
}

function customLoad(baseFree:BaseFreeplay){
    FlxG.save.data.cutsceneToPlay = "rika-era-el-impostor";
    FlxG.switchState(new ModState("EnterSongCutscene"));
}