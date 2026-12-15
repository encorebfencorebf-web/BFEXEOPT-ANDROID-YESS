import funkin.backend.assets.ModsFolder;
import funkin.backend.assets.Paths;
import funkin.backend.assets.AssetSource;
import sys.FileSystem;

class PackManager {
    public static var packs:Array<Dynamic> = [];

    public static function loadPacks(root:String):Void {
        packs = [];

        if (!FileSystem.exists(root)) {
            trace("[PackManager] Creating pack directory: " + root);
            FileSystem.createDirectory(root);
            return;
        }

        for (folderName in FileSystem.readDirectory(root)) {
            var folder = root + "/" + folderName;

            if (!FileSystem.isDirectory(folder))
                continue;

            registerPack(folderName, folder);
        }
        FlxG.save.data.packList = packs;
        FlxG.save.flush();
    }

    static function registerPack(id:String, folder:String):Void {
        trace("[PackManager] Registering pack: " + id);

        var library = ModsFolder.loadLibraryFromFolder("pack_" + id, folder, false, id, AssetSource.MODS);

        if (library == null) {
            trace("[PackManager] Failed to register pack: " + id);
            return;
        }

        Paths.assetsTree.addLibrary(library, AssetSource.MODS);

        packs.push({id: id, folder: folder});

        trace("[PackManager] Registered: " + id);
    }
}