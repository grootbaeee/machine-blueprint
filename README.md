# Machine Blueprint

**See everything inside your computer on one PDF: every slot, how it is wired, what you can upgrade, and which local AI models fit.**

## Which AI can my computer run?

**Find out before you download anything.** Machine Blueprint is made for exactly this decision: it lists which local AI models fit your graphics card and RAM, with an estimated speed. Then give the PDF to any AI and ask for the best setup. It already knows your machine.

> **It never goes online. Not even for updates.** No admin rights, no account, nothing to install. It only reads.

![The blueprint of a computer](pictures/blueprint.png)

## What you get

- **Every slot, used and free:** RAM, PCIe, M.2 NVMe, SATA, Thunderbolt, network
- **How it is wired:** which part hangs on which processor, a lane map, and who shares a link
- **What you can upgrade:** RAM, SSD and Wi-Fi card: replaceable, soldered, or not known
- **Which AI models fit,** with an estimated speed
- **Health:** drive wear, faults and heat, as far as the system tells a normal user
- **Honest gaps:** what cannot be read is called "not known". The report tells an AI to mark its own guesses with a percentage and "not confirmed"

## Two real examples

![Page 1 of both reports](pictures/examples.png)

- [A workstation with two Xeon processors and two NVIDIA cards](examples/workstation-linux.pdf), Linux
- [A MacBook Air M1 with 8 GB](examples/macbook-air-m1.pdf), macOS. Made with a test version shortly before 0.1.0, so small details look different now

## Use the script

One readable text file. Nothing to install.

**Linux and Mac**
```
bash machine-profile.sh --pdf
```
**Windows**
```
powershell -NoProfile -ExecutionPolicy Bypass -File machine-profile.ps1 -Pdf
```

The PDF is printed by Chrome, Edge, Chromium, Brave or Vivaldi if one is installed. Without one you get an HTML page: open it and choose Print, then Save as PDF. Without `--pdf` or `-Pdf` you get the report as text.

## Or use the app

The same scan with buttons: **Scan**, **Save PDF**, and questions about your computer. It can also ask a model that runs on your own computer (Ollama, LM Studio, llama.cpp).

![The start page of the app](pictures/start.png)

**[Download the app](https://github.com/grootbaeee/machine-blueprint/releases)** for Linux, Windows, Mac with Apple chip or Mac with Intel. Unpack it and start Machine Blueprint.

The app is not signed yet, so Windows and macOS warn about an unknown developer. If you don't want that, use the script.

## It never goes online

- No update check, no statistics, no downloads. Neither the script nor the app contacts the internet.
- The app can only talk to a model program on the same computer, and other addresses are refused.
- Checked on Linux by recording every connection of a full run: the script opened none, the app only looked for local models at 127.0.0.1.

**Updates are up to you.** The version is shown in the app and at the end of the PDF. Compare it with the newest version on this page, and download that if you want it.

## What has been tested

| System | Status |
|---|---|
| Linux, two Intel Xeon processors | works on a real computer |
| macOS 27, Apple M1 | works on a real computer |
| macOS on Intel | beta: tested with sample data only |
| Windows 10 and 11 | beta: tested with sample data only |

Something wrong or missing? Please open an issue with the name of your computer or board and what it should say.

## Before you buy parts

Check the maker's manual first. This report can be wrong, because some computers report wrong facts about themselves.

## Privacy

The report leaves out user names, computer names, serial numbers and network addresses. Read it before you share it, as with any report about your computer.

## Add your board

Some BIOSes report wrong limits. Checked values go into `source/specs/boards.txt`, one line per board, with the source.

## How it was made

The idea, the decisions and the testing on real computers are mine. The code was written with Claude Code.

## Build the app yourself

You need Node.js. From the main folder:

```
mkdir -p app/engine
cp machine-profile.sh machine-profile.ps1 app/engine/
cd app
npm install
npx electron .
```

`source/build.sh` and `source/build_windows.sh` put the two scripts together from their parts.

## License

Copyright (C) 2026 grootbaeee

[GNU General Public License, version 3](LICENSE) or later. You may use, change and share it. If you pass on a changed version, it must stay open under the same license. It comes without any warranty.

The reports you make belong to you. The app is built with [Electron](https://www.electronjs.org), which has its own license.
