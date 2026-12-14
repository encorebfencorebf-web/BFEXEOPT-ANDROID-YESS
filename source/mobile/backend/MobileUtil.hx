package mobile.backend;

import lime.system.System as LimeSystem;
import haxe.io.Path;
import haxe.Exception;

import lime.system.System;
import lime.app.Application;
import openfl.Assets;
import haxe.io.Bytes;
#if sys
import sys.FileSystem;
import sys.io.File;
import sys.io.Process;
#end

using StringTools;

/** 
* @Authors MaysLastPlay, ArkoseLabs, MarioMaster (MasterX-39), Dechis (dx7405)
* @version: 0.4.0
**/
typedef CustomStorageModeData = { modes:Array<ModeData> }
typedef ModeData = { Name:String, Folder:String }
class MobileUtil
{
	#if sys
	/** Nama package (samakan dengan packageName di project.xml). */
	public static function getPackageName():String
		return "com.bfexeopt2.codenameenginelegacy";

	/** Nama folder (samakan dengan file="..." di project.xml). */
	public static function getFileName():String
		return "bfexeoptfilev4";

	public static function getAssetDirectory():String
		return #if android haxe.io.Path.addTrailingSlash("/sdcard/Android/data/" + getPackageName() + "/files") #elseif ios lime.system.System.documentsDirectory #else Sys.getCwd() #end;

	#if android
	public static inline function getCustomStoragePath():String
		return AndroidContext.getExternalFilesDir() + '/storageModes.json';
	public static inline function getStorageTypePath():String
		return AndroidContext.getExternalFilesDir() + '/storagetype.txt';

	public static function getCustomStorageDirectories(?doNotSeperate:Bool):Array<String>
	{
		var curJsonFile:String = getCustomStoragePath();
		var ArrayReturn:Array<String> = [];

		if (FileSystem.exists(curJsonFile))
		{
			try {
				var rawJson:String = File.getContent(curJsonFile);
				var parsedData:CustomStorageModeData = haxe.Json.parse(rawJson);

				if (parsedData.modes != null) {
					for (mode in parsedData.modes) {
						if (mode.Name == null || mode.Folder == null) continue;

						if (doNotSeperate)
							// Keeping the "Name|Folder" format, so initDirectory() doesn't break
							ArrayReturn.push(mode.Name + "|" + mode.Folder);
						else
							ArrayReturn.push(mode.Name);
					}
				}
			} catch (e:haxe.Exception) {
				trace("Error parsing storage JSON: " + e.message);
			}
		}
		return ArrayReturn;
	}

	// always force path due to haxe
	public static var currentDirectory:String;
	public static function initDirectory():String {
		var daPath:String = '';
		if (!FileSystem.exists(getStorageTypePath()))
			File.saveContent(getStorageTypePath(), Options.storageType);

		var curStorageType:String = File.getContent(getStorageTypePath());

		// Paksa penyimpanan EXTERNAL supaya folder mod muncul di /sdcard/bfexeoptfilev4/
		// (menu Mobile Options disembunyikan, jadi pemain tidak bisa mengubah tipe ini).
		// Hapus baris di bawah ini kalau ingin kembali memakai pilihan tipe penyimpanan.
		curStorageType = 'EXTERNAL';

		/* Put this there because I don't want to override original paths, also brokes the normal storage system */
		for (line in getCustomStorageDirectories(true))
		{
			if (line.startsWith(curStorageType) && (line != '' || line != null)) {
				var dat = line.split("|");
				daPath = dat[1];
			}
		}

		/* Hardcoded Storage Types, these types cannot be changed by Custom Type
		 * paths using "/sdcard/" location because otherwise engine crashes. -ArkoseLabs
		 **/
		switch(curStorageType) {
			case 'EXTERNAL':
				// folder bernama sesuai file="..." di project.xml
				daPath = "/sdcard/" + getFileName();
			/* obb doesnt work and I dont wanna fix it -ArkoseLabs
			case 'EXTERNAL_OBB':
				daPath = "/sdcard/Android/obb/" + getPackageName();
			*/
			case 'EXTERNAL_MEDIA':
				daPath = "/sdcard/Android/media/" + getPackageName();
			case 'EXTERNAL_DATA':
				daPath = "/sdcard/Android/data/" + getPackageName() + "/files";
			default: //technically not needed but here for safety -ArkoseLabs
				if (daPath == null || daPath == '') daPath = "/sdcard/Android/data/" + getPackageName() + "/files";
		}
		daPath = Path.addTrailingSlash(daPath);
		currentDirectory = daPath;

		try
		{
			if (!FileSystem.exists(MobileUtil.getAssetDirectory()))
				FileSystem.createDirectory(MobileUtil.getAssetDirectory());
		}
		catch (e:Dynamic)
		{
			Application.current.window.alert("Looks like you doesn't have directory named\n" + MobileUtil.getAssetDirectory() +
			"\nBut maybe this couldn't be right, android loves to give errors like this\nPress OK & let's see what happens\nCurrent Error You Got:\n" + e, "Warning!");
			//lime.system.System.exit(1);
		}

		try
		{
			if (!FileSystem.exists(MobileUtil.getDirectory() + "mods/"))
				FileSystem.createDirectory(MobileUtil.getDirectory() + "mods/");
		}
		catch (e:Dynamic)
		{
			Application.current.window.alert("Looks like you doesn't have directory named\n" + MobileUtil.getDirectory() + "mods/" + 
			"\nBut maybe this couldn't be right, android loves to give errors like this\nPress OK & let's see what happens\nCurrent Error You Got:\n" + e, "Warning!");
			//lime.system.System.exit(1);
		}

		return daPath;
	}

	/**
	 * Requests Storage Permissions on Android Platform.
	 */
	public static function getPermissions():Void
	{
		if (AndroidVersion.SDK_INT >= AndroidVersionCode.TIRAMISU)
			AndroidPermissions.requestPermissions([
				'READ_MEDIA_IMAGES',
				'READ_MEDIA_VIDEO',
				'READ_MEDIA_AUDIO',
				'READ_MEDIA_VISUAL_USER_SELECTED'
			]);
		else
			AndroidPermissions.requestPermissions(['READ_EXTERNAL_STORAGE', 'WRITE_EXTERNAL_STORAGE']);

		if (!AndroidEnvironment.isExternalStorageManager())
			AndroidSettings.requestSetting('MANAGE_APP_ALL_FILES_ACCESS_PERMISSION');
	}

	public static var lastGettedPermission:Int;
	public static function chmodPermission(fullPath:String) {
		var process = new Process('stat -c %a ${fullPath}');
		var stringOutput:String = process.stdout.readAll().toString();
		process.close();
		lastGettedPermission = Std.parseInt(stringOutput);
	}

	public static function chmod(permissions:Int, fullPath:String) {
		var process = new Process('chmod -R ${permissions} ${fullPath}');

		var exitCode = process.exitCode();
		if (exitCode == 0) 
			trace('Success: Permissions for the ${fullPath} file have been set to (${permissions})');
		else
		{
			var errorOutput = process.stderr.readAll().toString();
			trace('ERROR: Request to change permissions for the (${fullPath}) file failed. Exit Code: ${exitCode}, Error: ${errorOutput}');
		}
		process.close();
	}
	#end

	public static function getDirectory():String
	{
		#if android	
		var _currentDirectory = currentDirectory;
		if (_currentDirectory == null || _currentDirectory == "") {
    	    trace("currentDirectory is null, initializing again...");
    	    _currentDirectory = initDirectory(); 
    	}
		return _currentDirectory;
		#elseif ios
		return LimeSystem.documentsDirectory;
		#else
		return Sys.getCwd();
		#end
	}

	/**
	 * Saves a file to the external storage.
	 */
	public static function save(fileName:String = 'Ye', fileExt:String = '.txt', fileData:String = 'Nice try, but you failed, try again!', ?alert:Bool = true):Void
	{
		final folder:String = #if mobile MobileUtil.getDirectory() + #else Sys.getCwd() + #end 'saves/';
		try
		{
			if (!FileSystem.exists(folder))
				FileSystem.createDirectory(folder);

			File.saveContent('$folder/$fileName', fileData);
			if (alert)
				Application.current.window.alert('${fileName} has been saved.', "Success!");
		}
		catch (e:Dynamic)
			if (alert)
				Application.current.window.alert('${fileName} couldn\'t be saved.\n${e.message}', "Error!");
			else
				trace('$fileName couldn\'t be saved. (${e.message})');
	}
	#end

	/**
	 * Extract folder `mods/` dari APK ke storage (getDirectory() + "mods/").
	 * Hanya jalan sekali per versi app (pakai file marker).
	 * Marker hanya ditulis kalau SEMUA file berhasil di-extract.
	 * Hapus file `.extracted_<version>` di folder mods untuk paksa ekstrak ulang.
	 */
	/**
	 * Revisi isi folder mods. Ekstrak hanya diulang kalau angka ini DIUBAH,
	 * bukan setiap kali versi aplikasi naik. Naikkan (mis. "2") hanya kalau isi mods berubah.
	 */
	public static inline var MODS_REV:String = "1";

	// ---- ekstrak mods bertahap (dipakai layar loading) ----
	static var modsList:Array<String> = [];
	static var modsResuming:Bool = false;
	static var modsFailed:Int = 0;

	static inline function modsMarker():String return getDirectory() + "mods/.extracted_rev" + MODS_REV;
	static inline function modsProgressFile():String return getDirectory() + "mods/.extracting_rev" + MODS_REV;

	/** true kalau mods revisi ini belum selesai di-extract. */
	public static function modsNeedExtract():Bool {
		#if mobile
		return !FileSystem.exists(modsMarker());
		#else
		return false;
		#end
	}

	/** Mulai ekstrak: kembalikan jumlah file yang akan diproses. */
	public static function modsExtractBegin():Int {
		#if mobile
		modsList = [];
		modsFailed = 0;
		try {
			var modsTarget = getDirectory() + "mods/";
			if (!FileSystem.exists(modsTarget)) FileSystem.createDirectory(modsTarget);
			// proses sebelumnya terputus: file yang sudah selesai dilewati
			modsResuming = FileSystem.exists(modsProgressFile());
			if (!modsResuming) File.saveContent(modsProgressFile(), "mulai");

			for (assetKey in Assets.list()) {
				var cleanPath = assetKey;
				var colonIndex = cleanPath.indexOf(":");
				if (colonIndex != -1) cleanPath = cleanPath.substring(colonIndex + 1);
				if (StringTools.startsWith(cleanPath, "mods/")) modsList.push(assetKey);
			}
		} catch (e:Dynamic) {
			trace('Mods Begin Error: $e');
		}
		return modsList.length;
		#else
		return 0;
		#end
	}

	/** Ekstrak satu file ke-i dari daftar. */
	public static function modsExtractStep(i:Int):Void {
		#if mobile
		var assetKey = modsList[i];
		try {
			var cleanPath = assetKey;
			var colonIndex = cleanPath.indexOf(":");
			if (colonIndex != -1) cleanPath = cleanPath.substring(colonIndex + 1);

			var fullPath = Path.join([getDirectory(), cleanPath]);
			if (modsResuming && FileSystem.exists(fullPath)) return;

			var dir = Path.directory(fullPath);
			if (!FileSystem.exists(dir)) FileSystem.createDirectory(dir);

			var bytes:Bytes = null;
			try bytes = Assets.getBytes(assetKey) catch (e:Dynamic) {}
			if (bytes != null) {
				// tulis ke file sementara lalu ganti nama: file setengah jadi tidak dianggap selesai
				var tmp = fullPath + ".part";
				File.saveBytes(tmp, bytes);
				FileSystem.rename(tmp, fullPath);
			} else { modsFailed++; trace('Gagal extract: $assetKey'); }
		} catch (e:Dynamic) {
			modsFailed++;
			trace('Mods Copy Error: $e');
		}
		#end
	}

	/** Selesai: marker hanya ditulis kalau semua file sukses. */
	public static function modsExtractEnd():Void {
		#if mobile
		try {
			if (modsFailed == 0) {
				File.saveContent(modsMarker(), "ok");
				try FileSystem.deleteFile(modsProgressFile()) catch (e:Dynamic) {}
			}
		} catch (e:Dynamic) {
			trace('Mods End Error: $e');
		}
		modsList = [];
		#end
	}

	/** Versi sekali jalan tanpa layar loading (cadangan). Tidak melakukan apa-apa kalau sudah selesai. */
	public static function copyMods():Void {
		#if mobile
		if (!modsNeedExtract()) return;
		var total = modsExtractBegin();
		for (i in 0...total) modsExtractStep(i);
		modsExtractEnd();
		#end
	}

	/**
	 * @param folders Optional list of specific folders (e.g. ["assets/data/"]). If null, copies all assets.
	 */
	public static function copyAssets(folders:Array<String> = null, onProgress:String->Int->Int->Void = null, onComplete:Void->Void = null):Void {
		#if mobile
		var rootTarget = getAssetDirectory();
		try {
			var assetList:Array<String> = Assets.list();

			var toCopy = assetList.filter(function(assetKey) {
				var cleanPath = assetKey;
				var colonIndex = cleanPath.indexOf(":");
				if (colonIndex != -1) {
					cleanPath = cleanPath.substring(colonIndex + 1);
				}

				if (!StringTools.startsWith(cleanPath, "assets/")) return false;
				if (folders == null) return true;

				for (f in folders) {
					if (StringTools.startsWith(cleanPath, f)) return true;
				}
				return false;
			});

			var total = toCopy.length;
			if (total == 0) {
				if (onComplete != null) onComplete();
				return;
			}

			for (i in 0...total) {
				var assetKey = toCopy[i];

				var cleanPath = assetKey;
				var colonIndex = cleanPath.indexOf(":");
				if (colonIndex != -1) {
					cleanPath = cleanPath.substring(colonIndex + 1);
				}

				var fullPath = Path.join([rootTarget, cleanPath]);

				var directory = Path.directory(fullPath);
				if (!FileSystem.exists(directory)) FileSystem.createDirectory(directory);
				var shouldCopy = !FileSystem.exists(fullPath);

				if (!shouldCopy) {
					try {
						var assetBytes = Assets.getBytes(assetKey);
						var localBytes = File.getBytes(fullPath);
						
						if (localBytes != null && assetBytes != null) {
							if (localBytes.length != assetBytes.length) {
								shouldCopy = true;
							} else {
								for (j in 0...localBytes.length) {
									if (localBytes.get(j) != assetBytes[j]) {
										shouldCopy = true;
										break;
									}
								}
							}
						}
					} catch (e:Dynamic) {
						shouldCopy = true;
					}
				}

				if (shouldCopy) {
					var bytes:Bytes = null;
					try {
						bytes = Assets.getBytes(assetKey);
					} catch (e:Dynamic) {
						try {
							var text:String = Assets.getText(assetKey);
							if (text != null) {
								bytes = Bytes.ofString(text);
							}
						} catch (e2:Dynamic) {
							trace('Failed to read text fallback for $assetKey: $e2');
						}
					}

					if (bytes != null) {
						File.saveBytes(fullPath, bytes);
					} else {
						trace('Could not extract data for asset: $assetKey');
					}
				}

				if (onProgress != null) onProgress(cleanPath, i + 1, total);
			}

			if (onComplete != null) onComplete();
		} catch (e:Dynamic) {
			trace('Asset Copy Error: $e');
		}
		#end
	}
}
