
import funkin.savedata.FunkinSave;
import funkin.backend.assets.ModsFolder;
import funkin.options.type.TextOption;
import SaveChecker;

function update(elapsed:Float) {
    for (menu in tree) {
        if (menu.rawName != "BH OPTIONS")
            continue;

        var hasResetButton = false;
        var hasCompleteButton = false;

        for (member in menu.members) {
            if (member.rawText == "Reset Save Data") {
                hasResetButton = true;
            }

            if (member.rawText == "Complete Story Mode") {
                hasCompleteButton = true;
            }
        }

        // Reset Save Data button.
        if (!hasResetButton) {
            var resetButton = new TextOption(
                "Reset Save Data",
                "Erase your save data."
            );

            resetButton.selectCallback = () -> {
                trace("Resetting save data...");

                FunkinSave.save.erase();
                FunkinSave.highscores.clear();
                FunkinSave.flush();

                FlxG.save.erase();
                FlxG.save.flush();

                FlxG.save.bind("CodenameEngine");

                trace("Save data erased.");

                new FlxTimer().start(0.1, function(_) {
                    FlxG.resetGame();
                });
            };

            menu.add(resetButton);
        }

        // Complete Story Mode button.
        if (!hasCompleteButton) {
            var completeButton = new TextOption(
                "Complete Story Mode",
                "Mark all Story Mode weeks as completed."
            );

            completeButton.selectCallback = () -> {
                trace("Completing Story Mode...");

                SaveChecker.completeEverything();
                FlxG.save.flush();

                ModsFolder.switchMod(ModsFolder.currentModFolder);
            };

            menu.add(completeButton);
        }

        break;
    }
}
