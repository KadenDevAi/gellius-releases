# Privacy

These notes describe Gellius 0.2.11, the current version.

Gellius keeps what you capture on your computer. It has no account, no cloud service and no
telemetry: no analytics, crash reports or usage statistics are sent anywhere.

**On Windows, one connection is outside Gellius's control.** When Gellius starts, Windows'
own Microsoft sign-in service contacts Microsoft's sign-in server (`login.live.com`) once.
Gellius gives it nothing from your library, but the connection is made by Windows and
encrypted, so Gellius can neither read it nor stop it. The Microsoft component that draws
Gellius's windows would also contact Microsoft on its own, so Gellius's installer blocks it
from the internet. Both are explained in
[On Windows](#on-windows-the-part-of-windows-that-draws-gelliuss-windows).

This page lists every network connection Gellius makes, so you can check it yourself (for
example with Little Snitch, LuLu or `nettop`). If you see a connection that isn't listed
here, it's a bug; please report it.

## Connections to the internet

| What | When | Where | What is sent |
|---|---|---|---|
| Search files download | First launch, and again only if the files are missing or damaged | `huggingface.co` (files `embeddinggemma-2-Q8_0.gguf`, 310 MB, and `mmproj-embeddinggemma-2-Q8_0.gguf`, 555 MB, from a fixed commit of `ggml-org/embeddinggemma-2-GGUF`), which hands the download to its own file servers under `hf.co` (seen in December 2026: `us.aws.cdn.hf.co`, on Amazon Web Services) | An ordinary file request with the user agent `Gellius/<version>`. Nothing from your library. |
| Update check | A minute after launch, then every 12 hours while Gellius is open, if **Look for updates automatically** is on (Settings → About); and when you press **Check Now** | `github.com` (the public `KadenDevAi/gellius-releases` repository's `latest.json`, a small file naming the newest version; versions before 0.2.6 ask for it under the repository's old name, and GitHub forwards the request), which hands the file to GitHub's own file servers (seen in December 2026: `release-assets.githubusercontent.com`) | An ordinary file request with the user agent `tauri-plugin-updater/<its version>`. Not your Gellius version, no ID, nothing from your library. |
| Update download | Only when you press **Restart to Update** | `github.com` (that release's `Gellius.app.tar.gz` on a Mac, or its `Gellius_<version>_x64-setup.exe` on Windows), handed on to GitHub's file servers as above | An ordinary file request, as above. |
| Licence check (Gellius Pro) | Only while a licence key is saved (Settings → Gellius Pro): when you paste it, about once a week after that, when you press **Check Again**, and when you press **Remove Key** (to free the key for another computer). Never without a key. | `api.polar.sh` (Polar, the store that sells Gellius Pro) | The key, Gellius's public store ID, and a random ID made for this computer when the key was pasted (or the ID Polar gave that registration), with the user agent `Gellius/<version>`. Nothing about you or your library. |
| Answer checker download (Macs with Apple silicon) | First launch, along with the search files; the first launch after updating to a version that has it; and again only if the file is missing or damaged | `huggingface.co` (file `bge-reranker-v2-m3-Q4_K_M.gguf`, 438 MB, from a fixed commit of `gpustack/bge-reranker-v2-m3-GGUF`), handed on to the same file servers as the search files | An ordinary file request with the user agent `Gellius/<version>`. Nothing from your library. |

Those are the only connections the app makes on its own. Each downloaded file is checked against a
SHA-256 checksum before it is used. To turn the download off, start Gellius with
`CORTIVE_NO_MODEL_DOWNLOAD=1` and place the files in
`~/Library/Application Support/Gellius/models` yourself. Without them, search by exact words
still works; search by meaning and by image do not. Without the answer checker (on a
computer that doesn't get it, or before its download finishes), search works the same and
answers are picked by their scores alone, with no model reading the question with each
answer. Either way, the question and your saves stay on your computer.

Hugging Face sees your IP address and the time of the download, like any website. Its
privacy policy applies to that request. The same goes for Polar and the licence check, and
for GitHub and the update check;
turn **Look for updates automatically** off and Gellius only checks when you press
**Check Now**. An update is installed only if it's signed with Gellius's key; one that isn't is refused and nothing changes.

Things that open in your browser only when you click them, and are then ordinary browsing:
- **Open source** on a capture, which reopens the page it came from.
- **Get the Extension** (in setup, Settings and the Library), which opens the Gellius
  extension's page on the Chrome Web Store (`chromewebstore.google.com`).
- The help link in the extension's settings.
- **Report a Problem** (Settings → Help, or the menu bar icon), which opens a draft email
  to support@gellius.app in your mail app with Gellius's version, macOS version and whether
  search, Screen Recording and the extension are working. You see the draft and send it
  yourself; Gellius sends nothing and attaches nothing.

During the beta every Pro feature is free, and Gellius only contacts the store if you paste a
licence key (a lifetime licence can be bought before the paid launch). The licence check is
the one connection above. Free users never make it; to stop it, remove your key. A key that
checked out keeps Pro on for 30 days without a connection (a lifetime key, for good), and if
Pro ends nothing you saved is deleted.

### On Windows: the part of Windows that draws Gellius's windows

On Windows, Gellius's windows are drawn by Microsoft Edge WebView2. Left alone, WebView2
contacts Microsoft on its own, and an app can't switch all of that off: Microsoft's
documentation says apps have no control over WebView2's diagnostic data. So Gellius doesn't
rely on switches alone. It shuts WebView2 off from the internet:

- **Gellius brings its own copy of WebView2**, in the `webview2-fixed` folder inside Gellius's
  own folder, instead of using the copy Windows shares between apps.
- **The installer has Windows Firewall block that copy.** For each program in that folder it
  adds an outgoing block rule named `Gellius WebView2 offline - …`. Adding a firewall rule
  needs administrator rights, so this is the one step where Windows asks for permission; the
  installer says so first. Updates find the rules in place and don't ask again. Uninstalling
  removes them (and asks once more).
- Gellius also turns off what it can inside WebView2: **SmartScreen**, which would send the
  addresses of pages shown to Microsoft, and **background networking and component
  downloads**.

Nothing else changes. Gellius's pages are built into the app and never come from the network,
so its windows work the same. The connections in the table above are made by
`Gellius.exe`, not WebView2, and still work. The WebView2 that other apps use is a
different file, and its rules and updates are untouched. Measured on Windows 10 with the block
in place, over two and a half minutes from launch: WebView2 made no connections at all, and
the window, search and the browser extension worked as before.

What the block doesn't cover:

- **If you choose No at the permission prompt**, Gellius installs and works, but its WebView2
  is not blocked. The installer tells you, and running it again asks again. Measured on
  Windows 10 without the block, with Windows' **Diagnostic data** setting at **Required**,
  over two and a half minutes from launch: WebView2 connected to a Microsoft 365 server
  within 15 seconds every time, and in one run also to an address in the range
  `edge.microsoft.com` uses. Gellius gives WebView2 nothing from your library to send, but
  the connections are encrypted, so their contents can't be checked.
- **If the installer is started from inside a Microsoft Store app** instead of File Explorer
  or your browser's downloads, Windows can keep the installed files in that app's private
  storage, where its permission prompt can't find them. The block isn't added and the
  installer says so; uninstall, then run the installer from File Explorer.
- **If Windows Firewall is turned off**, or another security product has taken over from it,
  the rules exist but nothing enforces them.
- **Windows' own sign-in service.** WebView2 can't reach the internet, but it can still ask
  other parts of Windows for things, and one of them goes online itself. Measured on Windows
  10 by watching every connection on the PC: about 7 seconds after Gellius starts, the
  Windows service "Microsoft Account Sign-in Assistant" (`wlidsvc`) connected to Microsoft's
  sign-in server, `login.live.com`, in 31 of 32 launches. It did not when Gellius wasn't
  started, nor when Gellius was started without WebView2. WebView2 starts that service
  itself each time, and none of eleven sets of WebView2 switches stopped it, including the
  names its own files use for this request. The request is the service's own (WebView2 most likely asks it for a
  token that identifies the device for diagnostic data, which then can't be sent). Gellius
  hands WebView2 nothing from your library, but the connection is encrypted and made by
  Windows, so Gellius can neither read it nor block it without breaking Microsoft sign-in
  for the whole PC. In 3 of those launches Windows' diagnostics service (`DiagTrack`) also
  connected to Microsoft within half a minute; it does that on its own schedule too, so
  whether Gellius's start caused it is not known. Windows' **Diagnostic data viewer**
  (Settings → Privacy → Diagnostics & feedback) shows what that service sends.
- **Looking up a name.** WebView2 asks your local network for a machine named `wpad` (how
  Windows looks for a proxy), and before connecting it may ask your network's DNS service for
  the address of a Microsoft server. The firewall stops the connections that would follow,
  but not the lookups, which carry a name and nothing else.

A crash report from WebView2 would be sent by those same blocked programs, so it can't leave
either: with one WebView2 process ended abruptly, nothing in Gellius connected anywhere in the
70 seconds that followed. WebView2's own network log of a launch lists only Gellius's built-in
pages and no outside address. Because this copy is Gellius's, Microsoft doesn't update it; each Gellius release
ships the newest one.

To check it yourself: the rules are listed in **Windows Defender Firewall with Advanced
Security → Outbound Rules**, and Resource Monitor (Network tab) or Microsoft's TCPView shows
the connections of the `msedgewebview2.exe` processes Gellius starts. There should be none.

## Connections inside your computer

The browser extension and the app talk over `http://127.0.0.1`, on the first free port
between 3456 and 3471. This traffic never leaves your computer.

- The app accepts connections only from this computer, only for the host names
  `127.0.0.1`, `localhost` and `::1`, and only from browser extensions: web pages are
  refused, and so is the app's own window, which doesn't need this connection. Other programs
  running as you could reach it, but they could already read your library file directly.
- A search returns at most 50 results.
- On first contact the extension asks the app for a pairing secret. The browser tells the
  app which extension is asking, and a web page can't pretend to be one. Gellius's own
  extension from the Chrome Web Store is trusted when it asks; any other extension, even the
  first to ask (a copy added by hand, or someone else's), has to be allowed by you in
  Settings → Browser Extension (Chrome Extension on Windows), and Gellius tells you when one
  asks. Every later request is signed with the secret. Reset in Settings disconnects every
  browser and makes a new secret.
- **Gellius for Safari** comes inside Gellius on a Mac and pairs another way, with no approve
  step: Gellius leaves its port and secret in a file only it and its own Safari extension can
  open (see [What is stored, and where](#what-is-stored-and-where)), and a small helper inside Gellius hands
  them to the extension. Safari lets an extension talk only to the helper packaged with it.
  After that, Gellius for Safari works like the Chrome extension: it talks only to Gellius on
  this Mac and sends the same things, listed below.

The extension reads no page and sends nothing until you press **Allow** on its welcome page,
which opens when it's installed and says what it reads. After that, it reads a page only
when you save it, unless you turn on "Tell me when I've already saved a page" (on the
welcome page or in the extension's settings), which is off until you do. The extension has
no access to any website until you save from one; turning the check on asks your browser to let
it read the sites you visit, and turning it off gives that access back.

What the extension sends to the app:

| What | When | What is sent |
|---|---|---|
| A capture | When you save a page, a selection or a link | The page address and title, the text you chose (a page's readable text or a selection), the text fragment that leads back to the passage, and the browser's name. For a link: the link's address and text and the page it was on; the linked page itself is not opened |
| "You saved this" check | Only if you turned on "Tell me when I've already saved a page": about 1.5 s after a page finishes loading | The page address, title and up to 12,000 characters of its text. The app compares it with your library and answers; it does **not** store the page |
| Duplicate check | Before a capture is sent | A hash of the capture's text and address |
| Search | When you search from the extension | Your search text |
| Health check | Every 30 seconds while the browser runs, and before each of the above | Only that it is the Gellius extension |

### Search for AI agents on your computer

While the app runs, it also answers searches from AI agents on the same computer. The Gellius
memory plugin for the Hermes agent uses it so its searches understand meaning, ranked exactly
like the app's own.

- **On a Mac** it is a private socket file,
  `~/Library/Application Support/Gellius/agent/search.sock`. Only your macOS account can use
  it: the folder and the socket are readable by you alone, and connections from any other user
  are refused.
- **On Windows** it is a named pipe with a random name, which Gellius writes to
  `%LOCALAPPDATA%\Gellius Data\agent\search.pipe`, a file only your Windows account can read.
  The pipe itself admits only your account, refuses connections from other computers, drops a
  connection from a program running as anyone else, and won't start if another program has
  already taken its name.
- Either way, that is the same set of programs that can already read your library file, so it
  opens nothing new. It is not a network port: web pages and other computers can't reach it.
- A search can't save, change or delete anything, and its answer is only capture ids and
  match scores, never titles, text or file paths.
- What is sent to it is the search text. Searches through it aren't counted in your search
  history, and the search text is never written to the log.
- It also answers Gellius's MCP server (below), and only while you allow AI apps.

### AI apps (MCP)

Claude, Cursor and other AI apps can read your library through Gellius's MCP server, **only
after you turn on Settings → AI Apps → Let AI apps read my library** (it is off until you do).

- An AI app starts Gellius itself as `Gellius --mcp` and talks to it through standard input and
  output. Gellius opens no network port for this. In that mode it opens no window and reads
  nothing itself: it passes each request to the running app over the private channel above,
  so it works only while Gellius is open.
- It can search, read a save's text, and list your collections. It can't save, change or
  delete anything.
- Passwords, PINs, keys, tokens and card numbers are replaced with
  `[hidden: looks like a password or key]` before anything leaves Gellius. A search whose words
  match a save only inside such a secret leaves that save out, so the answer can't confirm a
  guessed password. Masking recognises common ways of writing secrets. It can miss unusual ones,
  and a password that is a plain word can still be confirmed by guessing that exact word.
- Saved files are named, never located: an AI app gets the file name, not its folder.
- **Keep Out of AI Apps** in Settings leaves whole kinds of saves, collections and sites out of
  every answer, titles included.
- **What AI Apps Read** in Settings lists, for 90 days, each time an AI app searched or read,
  the app's name and which saves it was shown. That list is kept in the library
  (`agent_reads`), and **Clear** empties it. What was searched for isn't kept.
- **Connect** adds one entry, named `gellius`, to that app's own list of MCP servers and
  changes nothing else in it: Claude (`~/Library/Application Support/Claude/claude_desktop_config.json`;
  `%APPDATA%\Claude\…` on Windows), Cursor (`~/.cursor/mcp.json`), Codex and the ChatGPT app
  (`~/.codex/config.toml`), Gemini CLI (`~/.gemini/settings.json`) and GitHub Copilot
  (`~/.copilot/mcp-config.json`). Before changing a file it keeps the file as it was beside
  it, as `<name>.gellius-backup`. It only ever writes inside your home folder. **Disconnect**
  removes the entry.
- **The Claude extension** (`Gellius.mcpb`, attached to each release) is the same thing packed
  for Claude's Extensions settings: it starts the installed Gellius with `--mcp`, as above,
  and makes no connection of its own.
- What an AI app does with what it reads is up to that app. Most send it to their AI model's
  servers on the internet, under that app's own privacy terms. Your settings are kept in
  `agent_access.json` in the folder with the pairing secret.

## What is stored, and where

On your Mac, in your user account:

- **Library:** `~/Library/Application Support/Gellius Library/gellius.db` (SQLite). It holds the
  text of your captures, screenshots, notes, links, collections and the search vectors,
  including the vectors of passages read to answer questions (kept so they aren't read twice).
- **Upgrade backups:** before Gellius changes the library's format it saves a copy next to
  it (`gellius.db.bak…`); the three newest are kept, and none longer than 30 days, so a
  capture you delete doesn't outlive Recently Deleted in a backup.
- **Deleting:** a capture deleted for good (Delete Now, Empty, or after its 30 days in
  Recently Deleted) is overwritten in the library file, not just marked free, and its words
  are removed from the keyword index at once. Its passage vectors are overwritten as soon as it
  moves to Recently Deleted. Your disk itself may still hold old copies of
  any file (SSDs move data around); FileVault or BitLocker protects those.
- **Usage counts:** per day, how many searches you made, how many saved items you opened
  and how often you opened a source, in the library. Never what you searched for, saved or
  opened, and never sent anywhere. Settings → Your Use shows them.
- **Folder names:** Gellius was called Cortive before version 0.2.5, and until 0.2.6 its
  folders kept that name (`Cortive`, `cortive-ai`, `cortive.db`). The first time 0.2.6 or later
  starts, it renames them to the names here, on the same disk, so nothing is copied. If a
  folder can't be renamed, Gellius keeps using it under its old name, and Delete All Data
  removes it too.
- **Search files:** `~/Library/Application Support/Gellius/models`.
- **Pairing secret, paired extensions, shortcuts and logs:** `~/Library/Application Support/Gellius/`.
  The secret and pairing files are readable only by your user. Logs (`gellius.<date>.log`,
  the last 7 days) hold timings, counts, errors and file names, never the text you saved or
  searched for.
- **Safari pairing:** `~/Library/Group Containers/D7VR77BQHY.app.gellius/safari-pairing.json`,
  readable only by your user, and by Gellius for Safari: the port Gellius listens on and the
  pairing secret, nothing else. Gellius rewrites it when it starts and when you reset
  pairing, and Delete All Data removes it. Dragging Gellius to the Trash doesn't: macOS keeps
  that folder until you delete it.
- **Gellius Pro:** `licence.json` in the same folder, readable only by your user: whether
  you used a beta build, when a trial started, the latest date Gellius has seen (so moving
  the clock back doesn't stretch a trial), and, if you pasted one, your licence key and when
  it last checked out. Nothing about your library. The file is sealed with this computer's own
  ID (its hardware UUID; on Windows, its machine GUID), so it can't be edited or copied to
  another computer to unlock Pro there. That ID is only used for the seal: it isn't saved,
  logged or sent anywhere.
- **Open at login**, if on, is listed in System Settings → General → Login Items.
- **Card previews:** a picture of the first page of each PDF and each recording's waveform,
  so the Library doesn't redraw them every time. They are kept in the window's own storage
  (`~/Library/WebKit/app.gellius.desktop`; `com.cortive.desktop` before 0.2.6, moved on the
  first start of 0.2.6), not in the folders above. A preview is forgotten
  when its capture is deleted for good (at once, or after its 30 days in Recently Deleted,
  the next time the Library opens), and all of them by Delete All Data.

On Windows, in your user account:

- **Library and upgrade backups:** `%APPDATA%\Gellius Library\` (the same files as on a Mac).
- **Search files, pairing secret, paired extensions, shortcuts, the Gellius Pro file and logs:**
  `%LOCALAPPDATA%\Gellius Data\`, with the search files in its `models` folder. (The program
  itself is in `%LOCALAPPDATA%\Gellius`.) Gellius sets both of its folders, and the pairing files, so that only your Windows account can open
  them, whatever other programs have allowed on your user folder. (An administrator can still
  take them over, as on any PC.)
- **The window component's own storage** (WebView2): `%LOCALAPPDATA%\app.gellius.desktop\`
  (`com.cortive.desktop` before 0.2.6, moved on the first start of 0.2.6).
- **Gellius itself**, with its own copy of WebView2: `%LOCALAPPDATA%\Gellius\`, plus the
  Windows Firewall rules named `Gellius WebView2 offline - …` (see
  [On Windows](#on-windows-the-part-of-windows-that-draws-gelliuss-windows)).
- **Open at login**, if on, is listed in Settings → Apps → Startup.

Gellius does not encrypt the library itself. It is protected the way other files in your
account are: by your macOS login and, if you turn it on, FileVault; on Windows, by your
Windows sign-in and, if it's on, BitLocker or device encryption. Exports you save
(Markdown, JSON, images) are ordinary files in the folder you choose.

In the browser, in the extension's own storage (`chrome.storage.local`, or Safari's
equivalent for Gellius for Safari):

- **Unsent captures**, in full, until the app has received them (for example while the app
  is closed). The extension tries again every 30 seconds.
- **A short copy of sent captures:** the address, title and the first 2,000 characters of
  text, used for the extension's own search and counts when the app isn't running.
- Settings, and the address of the app on this computer.

These copies stay until you clear them: extension settings, **Reset Local History**.
Removing the extension removes them too. Deleting a capture in the app does not delete the
extension's short copy.

## What the app reads on your computer

- **Screenshots:** only the region you pick in the macOS screenshot tool. The app also
  reads the name of the app in front and the title of its front window, so the capture can
  say where it came from. macOS requires Screen Recording permission for both the
  screenshot and the window title; that is the only reason Gellius asks for it.
- **Clipboard:** only when you press the clipboard shortcut.
- **Files:** only files you import and folders you choose to watch.
- **Browser bookmarks, for Settings → Import:** opening Import looks in the usual places
  for Chrome, Edge, Brave, Vivaldi and Firefox (on Windows too) to see which browsers have a
  bookmarks file, and reads Chrome-family browsers' `Local State` file only for the names
  of their profiles, so each can have a button. A bookmarks file itself is read only when
  you click its button or choose the file. Firefox keeps bookmarks in the same database as
  its browsing history (`places.sqlite`), so to read it Gellius copies that database to a
  temporary folder only your account can open, reads the bookmarks (never the history),
  and deletes the copy straight away. Import reads files only: it fetches no pages.
- **Text in images and scanned PDFs** is read with Apple's Vision framework, on your Mac.

On Windows:

- **Screenshots:** only the area you pick in Windows' own screen picker. Windows hands the
  picture over on the clipboard, so after a screenshot the clipboard holds that picture.
  Gellius also reads the name of the program in front and the title of its window, so the
  capture can say where it came from; Windows doesn't ask permission for that.
- **Text in images and scanned PDFs** is read with Windows' own text recognition, and voice
  memos are decoded with Windows' own audio support, all on your PC.

## Removing everything

In Gellius: **Settings → Delete All Data** removes the library, backups, pairing, settings,
logs and card previews (and, if you choose, the search files), turns off opening at login,
and quits. On Windows it also removes the window component's storage
(`%LOCALAPPDATA%\app.gellius.desktop`) a few seconds after Gellius has closed: WebView2 keeps
copies of the card previews in its files until then.
Then, in the extension's settings, **Reset Local History**, remove the extension, and drag
Gellius to the Trash.

By hand: quit Gellius, delete `~/Library/Application Support/Gellius Library`,
`~/Library/Application Support/Gellius`, `~/Library/WebKit/app.gellius.desktop` (the card
previews) and `~/Library/Group Containers/D7VR77BQHY.app.gellius` (the Safari pairing), remove
the app, and remove the browser extension. Gellius for Safari goes with the app.

On Windows: after **Delete All Data** and the extension steps, uninstall Gellius in
**Settings → Apps → Installed apps**. Windows asks for permission once more, to remove the
firewall rules. Or skip Delete All Data and tick **Delete the application data** in the
uninstaller: it removes the library, the search files and the window component's storage too.
Unticked, the uninstaller leaves them, so a reinstall finds your library. By hand: quit Gellius, delete `%APPDATA%\Gellius Library`,
`%LOCALAPPDATA%\Gellius Data` and `%LOCALAPPDATA%\app.gellius.desktop`, uninstall Gellius, and
remove the browser extension.
