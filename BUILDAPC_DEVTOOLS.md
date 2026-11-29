# BuildAPC Developer Tools

Offline Roblox Studio plugin for inspecting the BuildAPC place.

## Install (Windows)

1. Download `Install_BuildAPC_DeveloperTools.bat` from this repository.
2. Double-click the downloaded BAT file and allow it to finish.
3. Close and reopen Roblox Studio.
4. Open the **Plugins** tab and click **BuildAPC Tools**.

The installer creates `%LOCALAPPDATA%\Roblox\Plugins` when needed and downloads the plugin Lua file there. It does not modify any place file.

## Included tools

- Project scan: counts instances and reports selected structural warnings.
- Select unanchored Workspace parts, excluding character models.
- Anchor selected parts with Studio Undo support.
- Office model name/count audit (target: six named office models).
- Purchase-related RemoteEvent/RemoteFunction name audit.

## Scope and safety

- No API key, external service, or HTTP request is used by the plugin itself.
- The installer downloads the plugin from this public repository.
- Diagnostics are heuristic. A warning can be intentional and must be reviewed.
- The purchase audit only locates remote objects by name. It does not verify or simulate a purchase.
- The plugin has not been runtime-tested inside the user's local Roblox Studio session. Review the Output window after loading.
