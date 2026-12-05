<div align="center">

<img src="docs/images/device-sleep.jpg" alt="Manna e-ink Bible reader" width="640">

# Project Manna

**A pocket e-ink Bible reader with one button.**<br>
The whole Bible on a small paper-like screen: no apps, no notifications, no distractions.

![Bible](https://img.shields.io/badge/Bible-World%20English%20Bible%20(British)-c8743a)
![Books](https://img.shields.io/badge/books-66-555)
![Board](https://img.shields.io/badge/board-Heltec%20Wireless%20Paper-2b6cb0)
![Screen](https://img.shields.io/badge/screen-2.13%22%20e--ink-444)
![Status](https://img.shields.io/badge/status-working%20prototype-2f855a)

**[🔌 Install Manna in one click](https://kasosolav.github.io/manna/#install)** · **[⬇️ Download v1.0](https://github.com/kasosolav/manna/releases/latest)** · [Screens](#-screens) · [Parts](#-everything-you-need-to-buy) · [Build it](#-build-it-in-5-steps) · [Buttons](#-one-button) · [Full guide](docs/GUIDE.md)

</div>

> **Based on [Paul Lagier's Pala One e-reader](https://github.com/PaulLagier/pala-one-firmware)**, his firmware 2.1 and his 3D printed case, used with his permission. Thank you, Paul! 🙏
> His original code stays in this repository's [`main`](https://github.com/kasosolav/manna/tree/main) branch; this branch is only Manna.


<p align="center"><img src="docs/images/manna-photo.jpg" alt="Manna: the e-ink Bible reader in its clear case, showing the handwritten Manna sleep screen" width="720"></p>

## 🍞 Why the name Manna?

In the wilderness, God fed his people with **manna**, bread from heaven, given fresh **every day**:

> *Then the LORD said to Moses, “Behold, I will rain bread from the sky for you, and the people shall go out and gather a day’s portion every day …*
> — Exodus 16:4 (WEBBE)

Manna was never only about food. It taught that:

> *… man does not live by bread only, but man lives by every word that proceeds out of the LORD’s mouth.*
> — Deuteronomy 8:3 (WEBBE)

That is what this little device is for: **daily bread from God's Word**. A small, quiet reader you can pick up every day, with nothing on it but Scripture.

---

## ✨ What it does

| | |
|---|---|
| 📖 **Whole Bible built in** | All 66 books of the World English Bible (British Edition), 31,098 verses. Public domain. |
| 🔎 **Go anywhere fast** | Bible → book → chapter → verse, picked from a number grid. |
| 🖋️ **Easy to read** | One clear text size. Each verse starts on a new line with its number. |
| 📍 **Always know where you are** | The bottom bar shows the reference, like `John 3:16-17`. |
| 🔘 **One button** | Click, double click, hold. That's all. |
| 🔋 **Low power** | Deep sleep when you stop reading. The e-ink screen keeps the text with no power. Battery life is not measured yet. |
| 🔖 **Remembers your place** | Turn it off and on: it opens where you stopped. Bookmarks too. |

## 📸 Screens

<table>
<tr>
<td align="center" width="50%"><img src="docs/images/device-menu.jpg" alt="Main menu"><br><b>Main menu</b></td>
<td align="center" width="50%"><img src="docs/images/device-books.jpg" alt="Book list"><br><b>Books of the Bible</b></td>
</tr>
<tr>
<td align="center"><img src="docs/images/device-chapters.jpg" alt="Chapter grid"><br><b>Pick a chapter</b></td>
<td align="center"><img src="docs/images/device-verse.jpg" alt="Reading John 3:16"><br><b>Reading</b></td>
</tr>
</table>

<sub>The screens are drawn from the real firmware layout. Device photo: concept mockup.</sub>

## 🛒 Everything you need to buy

### The parts

| # | Part | What exactly to look for | Approx. price |
|---|---|---|---|
| 1 | **Heltec Wireless Paper** (V1.2) | ESP32-S3 board with a 2.13" e-ink screen (250 × 122). Any LoRa band is fine (the radio is not used). Sold by Heltec ([heltec.org](https://heltec.org/project/wireless-paper/)) and its official AliExpress store, and by electronics shops. A spare SH 1.25 battery plug comes in the box. | ~$17–20 |
| 2 | **LiPo battery** | 3.7 V, size **583460** (62 × 34 × 5.8 mm), about **1500 mAh**. Best: one that already has a **JST-SH 1.25 mm 2-pin** plug. Backup size: 503450. | ~$5 |
| 3 | **USB-C cable** | A **data** cable (some cheap cables only charge, and the computer won't see the board). | ~$3 |
| 4 | **3D printed case** | Print the 5 parts in [`case/V2.0`](case/V2.0) yourself, or send the files to a print service. Clear filament, plus a little orange for the button cap, looks like the photos. | filament, or a print service |

### Case versions

| Version | What it is | Files |
|---|---|---|
| **2.0** (recommended) | The newest case. Redesigned, more detailed front and back housings (front 82.7 × 40.7 mm, back 88.6 × 40.7 mm). | [`case/V2.0`](case/V2.0) |
| **1.0** | The first case, simpler housings (77.7 × 40.7 mm). Kept for reference. | [`case/V1.0`](case/V1.0) |

Both versions have the same 5 parts (front housing, back housing, spacer plate, button plunger, button cap); the spacer plate, plunger and button cap are identical. Print **all five parts from one version's folder**. Both fit the same 583460 battery.

**Total for the parts: about $25–30**, plus printing. Prices change; check the shop.

### Tools

| Tool | Needed? |
|---|---|
| A computer with **Chrome or Edge** | ✅ Always, to put Manna on the board |
| **Soldering iron**, solder, **heat-shrink** tube, wire cutter | Only if your battery's plug doesn't fit (see below) |
| **Multimeter** | Recommended when you change a battery plug, to check + and − |
| Small screwdriver / tweezers | Helpful when you put it in the case |

> ⚠️ **Check the battery plug before connecting.** Many batteries come with a bigger **JST-PH 2.0 mm** plug, and the red/black wires are not always in the same order. **Red must go to + on the board.** Wrong polarity can destroy the board. If the plug is wrong, solder the spare SH 1.25 plug from the board's box onto the battery wires, red to red, black to black, one wire at a time.

## 🚀 Build it in 5 steps

1. **Get the parts** above. The board works on USB power alone, so you can start without the battery.
2. **Plug the board into your computer** with the USB-C cable. On Windows, install the [CP210x driver](https://www.silabs.com/developer-tools/usb-to-uart-bridge-vcp-drivers) if no COM port appears.
3. **Install Manna:** open **[kasosolav.github.io/manna](https://kasosolav.github.io/manna/#install)** in Chrome or Edge and click **Install Manna**. That's it.
4. **Press the button.** You see the Manna menu. Double click **Bible** and choose a book.
5. **Put it in the case** and connect the battery (optional).

Everything is explained with pictures in the **[step-by-step guide](docs/GUIDE.md)**.

## 🔘 One button

| Where | 1 click | 2 clicks | Hold | 3 clicks | 4 clicks |
|---|---|---|---|---|---|
| **Menus and book list** | next item | open | scroll fast | home | sleep |
| **Chapter / verse grid** | next number | open | open | back | sleep |
| **Reading** | next page | previous page | bookmark | home | sleep |

A double click means two quick presses (within about 0.3 s). Press once to wake it up.
The book list loops: after Revelation comes Genesis again. The chapter and verse grids always start at 1.

📶 **Upload books or change settings from your phone:** Manna has its own WiFi. See [Connect to Manna's WiFi](docs/GUIDE.md#connect-to-mannas-wifi).

## 📁 What's in this project

```
Project-Manna/
├── firmware/HeltecV1_2_Manna/   Arduino sketch (open HeltecV1_2_Manna.ino)
├── release/                     ready-to-flash files: firmware + Bible
├── bible/                       66 book files, one verse per line
├── tools/                       converter, USB uploader, image tools
├── case/                        3D printed case (V2.0 recommended)
└── docs/                        guide and pictures
```

<div align="center"><sub>Made with ❤️ for reading the Word, anywhere.</sub></div>
