# Gellius

**Save what you read. Find it again by what it meant.**

Gellius is a private knowledge base for your Mac or Windows PC. It keeps the pages, passages, PDFs, screenshots, documents, voice memos and clipboard snippets you choose to save, and finds them again by meaning, with an on-device model. Everything stays on your computer: no account, no cloud, no telemetry.

This repository holds Gellius's downloads and release notes. Gellius is free during the public beta.

## Install on a Mac

<a href="https://github.com/KadenDevAi/gellius-releases/releases/latest/download/Gellius.dmg"><img src="docs/download-button.png" alt="Download Gellius for Mac: free beta, Apple silicon, macOS 14 or later" width="374"></a>

Needs an Apple silicon Mac (M1 or later) with macOS 14 Sonoma or later.

1. **Open the download** and drag Gellius into Applications.
2. **Open Gellius** from Applications. Gellius is signed and notarized by Apple, so it opens like any other app.
3. **Follow the short setup.** It downloads the search files and asks for Screen Recording, which Gellius uses only when you take a screenshot capture.
4. **Add the Chrome extension** from the [Chrome Web Store](https://chromewebstore.google.com/detail/aebpbfkdpggpnigojbnhkcnemngjifia). It saves pages, passages and links with a right-click or a keyboard shortcut, and lets you search Gellius from any tab. If another browser is already connected to Gellius, approve the new one in Gellius's **Settings**.

The search files are about 1.3 GB and come from Hugging Face, once.

<details>
<summary><b>Prefer Terminal?</b> Install with one line instead of steps 1–2.</summary>

```bash
curl -fsSL https://raw.githubusercontent.com/KadenDevAi/gellius-releases/main/install.sh | bash
```

It downloads the latest release from this page, checks it against its SHA-256 checksum, puts Gellius in Applications and opens it. [Read the script](install.sh) first if you like; it's short.

</details>

## Install on Windows

Needs 64-bit Windows 10 or 11.

1. **Download** `Gellius_<version>_x64-setup.exe` from the [latest release](https://github.com/KadenDevAi/gellius-releases/releases/latest) and open it.
2. **Windows SmartScreen warns you** ("Windows protected your PC"), because the beta installer isn't code-signed yet. Click **More info**, then **Run anyway**.
3. **Agree to the terms.** The installer shows Gellius's terms of use, which include Microsoft's licence for WebView2, the part of Windows that draws Gellius's windows.
4. **Updating from an earlier Gellius?** Windows may ask for permission once. Choose **Yes** so Gellius can remove the Windows Firewall rules those versions added. A new install doesn't ask.
5. **Add the Chrome extension** from the [Chrome Web Store](https://chromewebstore.google.com/detail/aebpbfkdpggpnigojbnhkcnemngjifia), the same one as on a Mac.

On first launch Gellius downloads its on-device search files (about 865 MB, from Hugging Face). To see previews of iPhone (HEIC) photos, install Microsoft's free HEIF Image Extensions and HEVC Video Extensions. Updates arrive inside Gellius, like on a Mac.

## Use Gellius with Claude and other AI apps (MCP)

Gellius has a local MCP server, so AI apps on your Mac can search and read what you saved. It's read-only and off until you turn on **Let AI apps read my library** in Gellius's **Settings ▸ AI Apps**. It opens no network port: the AI app starts Gellius's own program, which talks only to the Gellius app running on your Mac.

- **Claude (desktop app):** download [Gellius.mcpb](https://github.com/KadenDevAi/gellius-releases/releases/latest/download/Gellius.mcpb), open it and choose **Install**. Then ask Claude about something you saved.
- **Codex, Claude Code, Gemini CLI, Zed, Goose, Jan and other apps that run a local MCP server:** copy the setup from **Settings ▸ AI Apps**, or add this to the app's MCP settings:

```json
{"mcpServers": {"gellius": {"command": "/Applications/Gellius.app/Contents/MacOS/cortive-desktop", "args": ["--mcp"]}}}
```

The tools are `gellius_search` (find saves by meaning or by words), `gellius_get` (read one save) and `gellius_collections` (what's in your library). Collections, sites and kinds you hide stay out of every answer, passwords and keys are masked, and **Settings ▸ AI Apps** shows the saves AI apps read most recently. What an AI app reads goes to that app, under its own privacy terms. Gellius finds what you saved; it doesn't write anything for you. On Windows, the MCP server is not yet tested.

### Hermes Agent

The [Gellius memory plugin for Hermes Agent](https://github.com/KadenDevAi/hermes-gellius) lets Hermes recall what you saved, read-only, with meaning search while Gellius is running (on Windows, Hermes needs Windows 11):

```bash
hermes plugins install KadenDevAi/hermes-gellius
hermes config set memory.provider gellius
```

## Privacy

[PRIVACY.md](PRIVACY.md) lists every connection Gellius makes. In short: the one-time search-files download (on a Mac with Apple silicon, also the 438 MB answer checker that helps pick answers), an optional update check against this repository, a licence check with Polar only if you've entered a Gellius Pro key, and nothing else. On Windows, two parts of Windows also contact Microsoft, which Gellius can't stop: WebView2, which draws Gellius's windows, sends Microsoft diagnostic information about the PC, and the Microsoft sign-in service connects when Gellius starts. Gellius gives them nothing from your library; [PRIVACY.md](PRIVACY.md#on-windows-the-part-of-windows-that-draws-gelliuss-windows) explains it. Your library never leaves your computer.

## Feedback

Report problems in [Issues](https://github.com/KadenDevAi/gellius-releases/issues), or use **Report a Problem** in Gellius (Settings → Help), which drafts an email to support@gellius.app.

© 2026 Kaden Desmarais. Gellius is free to use during the beta; the app's source code is not public.
