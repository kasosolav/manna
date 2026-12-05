# 📘 Manna build guide

From a box of parts to reading the Bible, step by step. No soldering needed.

**Contents**
1. [Get the parts](#1-get-the-parts)
2. [Connect the board to your computer](#2-connect-the-board-to-your-computer)
3. [Flash Manna](#3-flash-manna) (firmware + Bible)
4. [First start](#4-first-start)
5. [Battery and case](#5-battery-and-case)
6. [Using Manna](#6-using-manna)
7. [Build from source (Arduino IDE)](#7-build-from-source-arduino-ide)
8. [Change or update the Bible text](#8-change-or-update-the-bible-text)
9. [Problems and fixes](#9-problems-and-fixes)

---

## 1. Get the parts

| Part | What to look for |
|---|---|
| **Heltec Wireless Paper** | Version **V1.2** (printed on the back). V1.1 needs one change in the code, see [Problems](#9-problems-and-fixes). The LoRa frequency band does not matter. |
| **LiPo battery** | 3.7 V, size **583460** (62 × 34 × 5.8 mm), about 1500 mAh, plug **JST-SH 1.25 mm, 2 pins**. Backup size: 503450. |
| **USB-C cable** | A **data** cable. Some cheap cables only charge; the computer will not see the board with them. |
| **Case** *(optional)* | 3D print the files in [`case/V2.0`](../case/V2.0) (see [section 5](#5-battery-and-case)). Clear filament with an orange button looks like the photos. |

## 2. Connect the board to your computer

1. Plug the board into the computer with the USB-C cable. The board runs on USB power; no battery needed yet.
2. **Windows:** open *Device Manager → Ports (COM & LPT)*. You should see **Silicon Labs CP210x … (COM3)** or similar.
   - If you see **"CP2102 USB to UART Bridge Controller"** with a warning sign, the driver is missing.
     Install the **CP210x Windows driver** from [Silicon Labs](https://www.silabs.com/developer-tools/usb-to-uart-bridge-vcp-drivers):
     download, unzip, right-click `silabser.inf` → **Install**, then unplug and plug in the board again.
3. **Mac / Linux:** usually works without a driver (`/dev/cu.SLAB_USBtoUART` or `/dev/ttyUSB0`).

Write down the port name (for example `COM3`).

## 3. Flash Manna

You put **two files** on the board. Download both from the **[latest Manna release](https://github.com/kasosolav/manna/releases/latest)** (they are also in the [`release`](../release) folder):

| File | Goes to address | What it is |
|---|---|---|
| `manna-firmware.bin` | `0x0` | The Manna program |
| `manna-bible-webbe.bin` | `0x290000` | The whole Bible (66 books) |

> ⚠️ This erases what was on the board before.

### Easiest: one click on the Manna website

1. Plug the board in with a USB-C **data** cable.
2. Open **[kasosolav.github.io/manna](https://kasosolav.github.io/manna/#install)** in **Chrome** or **Edge** on a computer.
3. Click **Install Manna**, pick the board (often `CP2102` or `USB to UART`), click **Install**, and wait about a minute.

That's all. The options below are only needed if the website doesn't work for you.

### Option A: Espressif's web flasher (manual)

Works in **Chrome** or **Edge** on a computer.

1. Open **[Espressif's web flasher](https://espressif.github.io/esptool-js/)**.
2. Set **Baudrate** to `921600` and click **Connect**. Choose your port (for example *CP2102 … COM3*).
3. In the **Flash Address / File** table, add two rows:
   - `0x0` → `manna-firmware.bin`
   - `0x290000` → `manna-bible-webbe.bin`
4. Click **Program** and wait until it says it is finished (about 1 minute).
5. Click **Disconnect**, then unplug and plug in the board (or press its RST button).

### Option B: command line (esptool)

If you have Python: `pip install esptool`, then, in the `release` folder:

```bash
esptool --chip esp32s3 --port COM3 --baud 921600 write-flash 0x0 manna-firmware.bin 0x290000 manna-bible-webbe.bin
```

Change `COM3` to your port. On older esptool versions, write `write_flash` instead of `write-flash`.

### Option C: from source with Arduino IDE

See [section 7](#7-build-from-source-arduino-ide). Use this if you want to change the code.

## 4. First start

1. After flashing, the board restarts and shows the **Manna** menu.
2. Double click **+ Bible**: the 66 books appear.
3. Click to move down (or **hold** to scroll fast), double click a book.
4. Choose a chapter, then a verse, in the number grid (click = next, double click = open).
5. Read! Click for the next page.

The first time you open a big book (Psalms, Isaiah, Jeremiah), the board needs a few seconds to prepare the pages. After that it is fast.

## 5. Battery and case

1. **Check the battery plug** against the socket on the board: red wire = **+**. If the wires are the other way round, do not connect it. Use the spare SH 1.25 plug that comes with the board, or ask someone to swap the pins.
2. Plug the battery in. It charges whenever USB-C is connected.
3. Print and assemble the case (below).

### Print the case

The files are in [`case/V2.0`](../case/V2.0) (newest, recommended). [`case/V1.0`](../case/V1.0) is the older version.

| Version | Difference |
|---|---|
| **2.0** (recommended) | Redesigned, more detailed front and back housings (front 82.7 × 40.7 mm, back 88.6 × 40.7 mm) |
| **1.0** | First design, simpler housings (77.7 × 40.7 mm); kept for reference |

The spacer plate, button plunger and button cap are the same in both. Print all five parts from **one** version's folder.

| File | Part | Print |
|---|---|---|
| `ereader_front_housing.3mf` | front of the case (screen side) | 1× |
| `ereader_back_housing.3mf` | back of the case | 1× |
| `ereader_spacer_plate.3mf` | spacer plate (inside the case) | 1× |
| `ereader_button_plunger.3mf` | button plunger (inside the case) | 1× |
| `ereader_button_cap.3mf` | the button you press (orange looks great) | 1× |

- `.3mf` files open in most slicers (Bambu Studio, PrusaSlicer, Cura, OrcaSlicer). They may already contain print settings.
- **Before closing the case**, put the board and battery in and check that the screen sits flat, the USB-C port lines up, and the button clicks.

## 6. Using Manna

### The button

| Where | 1 click | 2 clicks | Hold | 3 clicks | 4 clicks |
|---|---|---|---|---|---|
| **Menus and book list** | next item | open | scroll fast | home | sleep |
| **Chapter / verse grid** | next number | open | open | back | sleep |
| **Reading** | next page | previous page | bookmark | home | sleep |

- **Two clicks** must be quick: within about 0.3 seconds.
- The book list loops: after the last book (Revelation) comes the first (Genesis). The chapter and verse grids always start at 1.
- **Sleep:** after 2 minutes without use (or 4 clicks) Manna shows the Manna picture and sleeps. **Press once** to wake it. It opens where you stopped reading.
- **Bookmarks:** hold while reading to save one. Find them in *Main menu → Bookmarks*.

### The reading screen

<img src="images/screen-verse.png" alt="Reading screen" width="500">

- Each verse starts on a new line with its number.
- Bottom right: the verses on this page (`John 3:16-17`). Bottom left: how far you are in the book.

### Connect to Manna's WiFi

Manna makes **its own small WiFi network**. You don't need internet or a router. Use it to upload books, change settings and manage bookmarks from a phone or computer.

**1. Start WiFi on Manna**

1. Go to the main menu (3 clicks).
2. Click until **Upload** is selected, then **double click**.
3. The screen now shows the WiFi name, the password and the address:

<img src="images/screen-wifi.png" alt="Manna WiFi screen" width="500">

The WiFi name ends with 6 letters and numbers that are different on every Manna (for example `MANNA-1A2B3C`). The password is always **`mannaread`**.

**2. Join the WiFi**

| On a phone | On a computer |
|---|---|
| Open **Settings → Wi-Fi**. | Click the **WiFi icon** (Windows: bottom right; Mac: top right). |
| Tap **MANNA-…**. | Click **MANNA-…** → **Connect**. |
| Type the password **`mannaread`**. | Type the password **`mannaread`**. |

> 📱 Your phone may say **"No internet connection"**. That's normal: Manna's WiFi is only for talking to Manna. Choose **"Stay connected"** / **"Keep"** if asked. If your phone keeps jumping back to your home WiFi, turn **mobile data off** for a moment.

**3. Open the Manna page**

Open a web browser (Chrome, Safari, Edge…) and type the address shown on the screen, usually:

```
http://192.168.4.1
```

Type it in the **address bar** at the top, not in a search box. Use `http://`, not `https://`.

**4. What you can do there**

| Page | What it's for |
|---|---|
| **Home** | Upload books: choose one or many `.txt` files, keep the folder `Bible` (or type another folder), press **Upload**. You see OK / FAILED for each file. |
| **Files** | See all books, move them into folders, delete them, set the page a book opens at. |
| **Bookmarks** | See, open, delete and export your bookmarks. |
| **Settings** | Menu text size, how long before Manna sleeps, line spacing, your own sleep picture. |

**5. Finish**

Click Manna's button **once** to turn WiFi off and go back to the menu. WiFi also turns off by itself after **15 minutes** without uploads. Manna doesn't sleep while WiFi is on, so turn it off to save battery.

| Problem | Fix |
|---|---|
| I can't see **MANNA-…** in the WiFi list | Check that the Upload screen is showing. Wait 10 seconds and refresh the list. Move closer. |
| "Wrong password" | Type `mannaread` in small letters, no spaces. |
| The page doesn't open | Check you are still on the MANNA WiFi. Type `http://192.168.4.1` exactly. Turn mobile data off. |
| The page stopped working | WiFi turned off after 15 minutes. Start **Upload** again on Manna. |

## 7. Build from source (Arduino IDE)

1. Install **[Arduino IDE 2](https://www.arduino.cc/en/software)**.
2. **Board support:** *Boards Manager* → search **esp32** → install **esp32 by Espressif Systems** (tested with 3.3.12).
   - If the download is very slow or stuck (GitHub is slow in some countries), add this URL in
     *File → Preferences → Additional boards manager URLs* and install again from there:
     `https://jihulab.com/esp-mirror/espressif/arduino-esp32/-/raw/gh-pages/package_esp32_index_cn.json`
3. **Libraries** (*Library Manager*): `heltec-eink-modules`, `Adafruit GFX Library`, `U8g2_for_Adafruit_GFX`.
4. Open `firmware/HeltecV1_2_Manna/HeltecV1_2_Manna.ino`. Keep the three files in that folder together;
   `partitions.csv` gives the Bible its 5.4 MB of space.
5. *Tools → Board* → **Heltec Wireless Paper**, *Tools → Port* → your port.
6. Click **✓ Verify**, then **→ Upload**.
7. Put the Bible on the board. Either:
   - flash `release/manna-bible-webbe.bin` to `0x290000` (see [Option B](#option-b-command-line-esptool)), or
   - run `python tools/upload_books_usb.py bible --folder Bible --port COM3` (needs Python and the Arduino ESP32 package), or
   - use the WiFi upload page and select all 66 files in the `bible` folder, folder name `Bible`.

> Uploading new firmware does not touch the Bible storage. Flashing a Bible image replaces all books and the page caches.

## 8. Change or update the Bible text

The book files are plain text, one verse per line:

```
Genesis 1:1  In the beginning, God created the heavens and the earth.
```

To make them from another **public domain or licensed** translation in USFM or USX format:

```bash
python tools/usfm_to_manna.py <folder with .usfm/.SFM/.usx files> -o bible
```

It keeps the verse text exactly as it is, removes footnotes, headings and codes, skips books that are not part of the 66, and prints checks (verse counts, size, longest verse). Then flash or upload the files as in section 7.

- The reader font supports Latin letters. Right-to-left and other scripts (Arabic, Kurdish, …) need new fonts and are not supported yet.
- Curly quotes are shown as straight quotes on the device.

## 9. Problems and fixes

| Problem | Fix |
|---|---|
| No COM port appears | Install the CP210x driver (step 2). Try another USB cable (data cable). |
| Arduino can't find "Heltec Wireless Paper" | Install **esp32 by Espressif Systems** in Boards Manager. |
| ESP32 download stuck at 0 MB | Use the mirror URL in [section 7](#7-build-from-source-arduino-ide). |
| Upload fails "port busy" | Close the Serial Monitor and other programs using the port. |
| Board label says **V1.1** | In the `.ino`, change `EInkDisplay_WirelessPaperV1_2` to `EInkDisplay_WirelessPaperV1_1` (all places), then build from source. |
| Double click opens nothing | Click faster: both clicks within about 0.3 s. |
| Battery shows `--` or 0 % | Normal without a battery. |
| Book list is empty | The Bible was not flashed. Flash `manna-bible-webbe.bin` to `0x290000`. |
