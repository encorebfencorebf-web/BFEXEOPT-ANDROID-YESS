import flixel.FlxG;
import flixel.FlxCamera;
import flixel.FlxSprite;

var pauseCam:FlxCamera;
var labels:Array<FunkinText> = [];
var options:Array<String> = [];
var ready:Bool = false;
var touchCams:Array<FlxCamera> = [];

function getDescription(songName:String):String {
    return switch (songName) {
        case "guater-game": "SPONGEPHANES, the guater god, has appeared to take over bikini bottom with his minions, but according to the prophecy, the great SPONGEWARRIOR will stop him! Esto es fútbol al rojo vivo!!";
        case "f-is-for-fevil": "When sea and thunder came to one. When reality and reason barely lasts. If dreams can come true, what does that say about nightmares?";
        case "infinete": "Theorist talk about \"the Kenny brothers\", some SpongeBob sprites with human faces, the community has named them: Tommy, Temmy ,Timmy, Tammy and Tummy Kenny and believe they represent the 5 capital sins. Frank is also here. I don't even know who that is I think it's their older brother?";
        case "infinete-es-mix": "Las PUTAS teorias hablan de los \"hermanos en acción y aventura, Franciscos\", algunos pantalones cuadrados arte de videjuego con caras de tío, la comunidad los llama: \"Pepe\", \"Juan\", \"Franco\", \"Fran\" y \"Ioel\", representan los 5 pecadores de la capital tio, también esta su hermano tío, su hermano y los globos, joder viva españa coño. Quieres que te lo traduzca y adapte automáticamente en otros idiomas, cualquier cosa dime!";
        case "sunderwater": "Our favorite musician SQUIDWIRDY has been wondering where his neighbours, SUBARU and BOB EL TRISTE, have been. Suddenly, a not so familiar voice calls out from the dark, is that...? SPONGEBUD SQUAREGUY?";
        case "catch-and-fish": "After their trip to El Caribe, BOYFRIDAY and SAMANTHA go visit the deep seas of Galicia, only to find JOSE JUAN (An evil version of jose) one of SPONGEPHANES closest friends and the reincarnation of JESUS himself";
        case "bubbletwister": "After SUBARU died tragicly, BOB EL TRISTE's love for him never stopped, so he made a deal with an uknown entity to enter UNDERGUTATER LIMBO so he can meet his lost love again, but SUBARU isn't very happy to see him...";
        case "vash-a-morir": "Pachy the Pirate has finally found the lost spongebob episode on a... DVD? Written in blood it spells \"DVD AMARILLO\". What our favorite pirate didn't expect, was to find a hiperrealistic bleeding spongebob that would hypnotize him into literally shitting himself to death.";
        case "paracetamol": "Our least favorite boss, KRABITY PATTITI, told BOB to get more ketchup, but when he came back, he found his restaurant covered in it. It seems like the ketchup was some type of drug and is making everyone hallucinate! BOB became MR KETCHUP, and is now seeking revange from KRABITY and his awful oponion on burgers.";
        case "ups-me-caigo": "While Miyamoto was sealing Tails Doll in Nintendo's headquarters, Sakurai finds out that there's another possible threat to the company, and, as such, it must be neutralized.";
        case "rent-due": "Hu The Man, the human, has been searching for his friends from Instituto Sonic, sadly, he found them all dead by the hands of USA. Hu The Man will now get his revenge.";
        case "rumbeling": "After BIKINI BOTTOM went crazy, PAKMA and his partners are trying to get the secret formula to put an end to this madness, but they're not the only ones seeking to obtain it";
        case "powerscaling": "Finally, BOB and his friends found the BURGER-GEM, but... a strange light beam hit BOB... turning him into the mean but powerful MERMAID BOB. It's time for the villian to take action and stop him for a greater good.";
        case "barnacles": "BARNACLES GUY has invited RAINBOWDASH and SANS to his house for a lovely picnic, but with one condition, to not enter the library... Like Adam and Eve, they go into it only to find the bodies of all his lost friends, they try to escape, but it's too late, HE found them.";
        case "made-in-china": "TEMUBOB is a bootleg version of BOB, a human soul resides in it, trapped by SPONGEPHANES after losing in his game, doomed forever to generate content farm videos on YOUTUBE";
        case "flintstone": "After the events of VASH A MORIR, PATCHY and DVD became close friends, but patchy is still trying to find that lost episode. Seems he finally did. The SPONGEBOB episode where everyone dies and it's banned in 7639 countries";
        case "pool-parti": "After the events of GUATER-GAME, our hero, SPONGEWARRIOR, unlocked a new form thanks to the prophecy, EL SUPER-GUERRERO. With this new form, he will finally stop SPONGEPHANES, who has conquered all of BIKINI BOTTOM";
        case "mega-mortal-madness": "Many year have passed from the events of POOL PARTI, after SPONGEWARRIOR killed SPONGEPHANES, he freed all his prisioners in the process, freeing his lost gone brother, HORROR BOB, now, he will take revenge and finish the prophecy once and for all. SPONGEWARRIOR, on the other hand, already archived ULTRA-GUERRERO, but his age is starting to cause him trouble.";
        case "i-am-back": "SPONGEPHANES has been trapped by a mysterious entity called... XEROPANTS? Seems to be an old friend of SPONGEPHANES, trying to get back to the spotlight through his mod. SPONGEPHANES called his most powerful minion to help: CUCARACHA-BOB";
        case "wordle": "In his younger days, SPONGELORD was hosting a party with his friend POOPWARRIOR and the WORDLELINGS, his children, seems like you were... also invited?";
        case "fertility": "In order to find a way to reproduce asexually, MEI finds FATAL BOB, who teaches MEI the art of MYTOSIS, sadly, because of the quantity of copies, his world is slowly crashing.";
        case "so-retro": "01010011 01101111 00100000 01110010 01100101 01110100 01110010 01101111";
        case "realbobb": "Mmmmm... real....";
        case "no-phone-zone": "A young group of adults that should be getting jobs insted of going camping have been cornered by the old grumpy HYPNO-BOB, who cuts all signal from his woods and teaches humans how to live without WI-FI.";
        case "chromosome": "This stupid black and white mutant cat has lost his precious spongebob balloon, following it to the balloon cementery, where they will say their last goodbye";
        case "daddatel": "Our favorite sponge, DPONGEPANTI challanges BOBFRIEND to a friendly rap battle, will BOBFRIEND resist to the urge to gamble? Who cares I love to gamble, GAMBLE BOB FRIEND, DO IT!!!";
        case "try-and-trong": "Sandy is in a recognition journey to find the 2 aliens that have arrived to Bikini Bottom, morphing into its citicens and slowly replacing them, her job is to capture them before they start reproducing.";
        case "steamunlocked": "It seems you shouldn't have pirated your version of The Binding of Isaac from that sketchy website... Countless universes have had the misfortune of being corrupted by CRISBOBAL, Spongephanes' secret weapon for expanding his domain. Now it's up to poor little Isaac to defend his world and every Steam library, without knowing what's at stake.";
        case "aloha-aloha": "UNDERGUATER-LOVER, also known as @Underwater36649, was finally able to invoke a meeting with his lord and saviour SPONGEPHANES, but by mistake she also brought KEVIN with them, PHANES best friend";
        case "go-to-eat": "SPONGEWARRA, this universe version of the SPONGEWARRIOR, was just on a walk when BOB THE KILLER appeared. Now he is trying to MAKE WARRA eat his BURGERS, by all means necessary.";
        case "pneumonoultramicroscopicsilicovolcanoconiosis": "ABOBTI wants to get stronger... so he summons FUCKFACE in a satanic ritual, and asks him to be... invincible...";
        case "carmaland-retake": "CARMEN was playing SPONGEBOB AND THE LOST SPATULA when a weird entity with an inmense love to the youtube series KARMALAND called BYSTAXX777 sucked her into this weird mixed realm";
        case "pop-a-corn": "Our cast has made a plan to reset SPONGEPHANES and try to escape his digital circus. They will sing a song, distracting him, while BANSHI tries and resets him. Maybe only then they will recover their human forms and flee from his playground";
        case "spotting": "XAVIGAMERS just found a way to summon SPONGEBRINE in his minecraft world! It didn't go as plan though... he will have to use the power of the EMERALD MOON!";
        case "unheard": "S-TERNON was just an innocent follower of SPONGEPHANES, inspired by his mod and creativity, he also wanted to make his own mod. After several attemps, each one growing older, better, and more talented, he finally has something he is proud to show";
        case "la-playa": "Just a sunny day in the beach.";
        case "kaka": "Mei had enough with postroff not paying rent for months, so she sends him to playtest her new and unfinished spongebob mod, so unfinished that not even i know what's out there...";
        case "ayuda-por-favor": "In a SPONGEPHANE's nightmare, SPONGELORD started his plan to corrupt everything and everyone with his XSquareVirus, turning them into their mindless minions. Only SPONGEPHANES is left, fighting the corruption as hard as he can.";
        case "for-you-someday": "Before the events of BUBBLETWISTER, BOBELTRISTE put his feelings into this letter, a letter with the hope of finding its addressee, the one long gone.";
        case "corre-corre-que-te-pillo": "SPONGEPHANES is... back? And terrorizing back again bikini bottom! It's time for... base SPONGEWARRIOR? to... stop him...?";
        case "sorry-missclick": "Just when Sandy thought she could get a break, another alien species called the among bobs are sent into bikini bottom to mine resources for a strange space company. However, one of these creatures seems to have a different goal in mind... can you find the impo- oh fuck i just spilled water all over my keyboard holdon";
        case "tu-puta-madre": "While exploring the infenete isles, the Kenny Bros. are ambushed in the 'Green Forest of Illusion'. Upon waking up, Tummy Kenny finds himself face to face with his sometimes lost brother, Tymmy Kenny, who has taken on quite the lust for vengeance. Things are really getting puta in this madre!";
        case "perdizone": "Maybe you shouldn't have done that satanic ritual to beat LV 9 of Mario Zone. Satanpants has appeared and he will collect every zone game in minijuegos.com, you are the next one in his collection.";
        case "online.bob": "After FUNNY.BOB sneaked into the FUNKIPEDIA, he's gotten enough relevance to get his own song in BIKINI HORRORS... but... fame brings consequences...";
        case "miles-de-likes": "EN ESTE VIDEO VEREIS COMO JUEGO AL JUEGO ESTE DE LOS COJONES QUE NO PARAIS DE PREGUNTAR QUE JUEGUE. NO ME HA GUSTADO. DONARME A MI PATREON Y PAYPAL EN EL ELACR DE ABAJITO ^^^^^^";
        case "rempalago": "Many POWERFUL BEINGS have appeared after the events of POWERSCALING, seeking to be the STRONGEST character in the entire GUATER GAME. ZARRIOR, the HEIR, will have to prove himself WORTHY against his masters, SHAGGYBOB and MATTPANTS! fernando abre el tenkaichi";
        case "fortnite4": "ok so there was this time that 2 dumbass kids tried to sneak into my house and i was like 'YO WTF MAN YOU CAN'T SNEAK INTO MY HOUSE I'M CALLING THE COPS' but then i remembered 'wait... i'm an evil demon from the corn maze this ain't even my house' so i pulled up my scary suit and got to work cause i was hungry lol. I'm 48, single and sexy";
        case "who": "you all know spongebob squarepants... or do you?. What if everything and everyone you ever knew were replaced with self inserts?...\nwell... the real question is...\nwho really IS the self insert here...?";
        case "finister-finds": "Without mortality to bind you to a realm...\nWith no dimension too far...\nWhat is it that makes you, you?\nWhen you've traveled it all,\nSeen the end of all worlds\nWhat's left?\nVes mama te dije que el conservatorio serviria para algo";
        case "la-odisea-de-cobalea": "Who the FUCK are these people??\n\n\n\nOh it's the guy from SteamUnlocked";
        case "kekkan-draiton": "After surviving hell itself, Poja eventually grew bored of torturing Kevin and escaped from her grasp. Eventually, he found the new love of his life: Komni. To celebrate their newfound love, the two decided to have a romantic dinner at the Sacred Tree, where i'm sorry i cannot fulfill this request as it contains hate speech, my sole purpose is to be helpful and assist you as an ai.";
        case "trick-or-trouble": "Many years have passed since the last SPONGEWARRIOR died at the hands of HORROR BOB, but, the endless loop or the prophecy can't be stopped. A new spiritual succesor has appeared, SPONGEWARLORD. It's time to end HORROR BOB and his kasekuaces.";
        case "guater-game-lefa-mix": "SPONGEPHANES, the guater god, has appeared to take over bikini bottom with his minions, but according to the prophecy, the great SPONGEWARRIOR will stop him! Esto es fútbol al rojo vivo!!";
        default: "No song.";
    };
}

function shortName(name:String):String {
    return switch (name) {
        case "Resume": "Resume";
        case "Restart Song": "Restart";
        case "Change Controls": "Controls";
        case "Change Options": "Options";
        case "Exit to menu": "Exit";
        case "Exit to charter": "Chart";
        default: name;
    };
}

function addImage(x:Float, y:Float, path:String, scale:Float) {
    var spr = new FlxSprite(x, y).loadGraphic(Paths.image(path));
    spr.scale.set(scale, scale);
    add(spr);
}

function create(event) {
    options = event.options;
    event.cancel();

    pauseCam = new FlxCamera();
    pauseCam.bgColor = 0xC2000000;
    FlxG.cameras.add(pauseCam, false);
    cameras = [pauseCam];

    addImage(-240, -319, 'menus/pause/pause_note', 0.35);
    addImage(-280, -435, 'menus/pause/pause_box', 0.6);
    addImage(500, 250, 'menus/pause/starved_pause', 0.7);

    // nama lagu yang sedang dimainkan
    var meta = PlayState.SONG.meta;
    var title:String = (meta.displayName != null && meta.displayName != "") ? meta.displayName : meta.name;
    var songText = new FunkinText(470, 20, 585, title.toUpperCase(), 34);
    songText.setFormat(Paths.font("KrabbyPatty.otf"), 34, 0xFF592004, "left");
    songText.borderSize = 0;
    add(songText);

    // deskripsi di bawah nama lagu (turun otomatis kalau judulnya 2 baris)
    var descText:String = getDescription(meta.name.toLowerCase());
    // huruf dikecilkan untuk deskripsi yang panjang supaya muat di kotak
    var descSize:Int = descText.length > 300 ? 17 : 20;
    var desc = new FunkinText(470, songText.y + songText.height + 10, 585, descText, descSize);
    desc.setFormat(Paths.font("KrabbyPatty.otf"), descSize, 0xFF000000, "left");
    desc.borderSize = 0;
    add(desc);

    labels = [];
    var spacing:Float = Math.min(120, 600 / options.length);
    for (i in 0...options.length) {
        var label = new FunkinText(30, 60 + (i * spacing), 0, shortName(options[i]), 70);
        label.setFormat(Paths.font("KrabbyPatty.otf"), 70, 0xFFFFFFFF, "left");
        label.borderColor = 0xFF000000;
        label.borderSize = 2;
        labels.push(label);
        add(label);
    }

    // tombol bawaan engine, kameranya dibuat paling akhir supaya tampil di depan
    addDPad("UP_DOWN");
    addButton("A");
    addDPadCamera();
    addButtonCamera();
    touchCams = [];
    for (d in mobileManager.dpads) touchCams.push(d.camera);
    for (b in mobileManager.buttons) touchCams.push(b.camera);

    ready = true;
    changeSelection(0);
}

function update(elapsed:Float) {
    if (!ready) return;

    if (controls.DOWN_P) changeSelection(1);
    if (controls.UP_P) changeSelection(-1);
    if (controls.ACCEPT) selectOption();
}

function changeSelection(change:Int) {
    curSelected += change;
    if (curSelected < 0) curSelected = options.length - 1;
    if (curSelected >= options.length) curSelected = 0;

    // ganti warna langsung, tanpa tween
    for (i in 0...labels.length) {
        labels[i].color = (i == curSelected) ? 0xFFFCFF5E : 0xFF9A6E29;
        labels[i].alpha = (i == curSelected) ? 1.0 : 0.6;
    }
}

function destroy() {
    // buang kamera tombol supaya tidak menumpuk setiap kali pause
    for (cam in touchCams)
        if (cam != null && FlxG.cameras.list.contains(cam))
            FlxG.cameras.remove(cam);
    touchCams = [];

    if (pauseCam != null && FlxG.cameras.list.contains(pauseCam))
        FlxG.cameras.remove(pauseCam);
}
