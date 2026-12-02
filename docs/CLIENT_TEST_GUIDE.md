# Client Test Guide (for the person who owns the Pendant)

Short, plain steps. Each test takes about 10 minutes of your time, plus one overnight run. Please do them in the order given, and send back exactly what is asked.

## Before every test

1. Charge the Pendant and tap it so it is awake.
2. Close the official Limitless app on every phone near you (swipe it away completely). The Pendant can only talk to one device at a time.
3. Quit the Mac tool if it is running.

## Test A: capture a test recording (Mac)

1. Tap the Pendant and read this out loud for about one minute, at normal volume: "This is a test recording for Rememo AI. Today is [say the date]. One, two, three, four, five. The quick brown fox jumps over the lazy dog." Please do not say anything private.
2. Wait 2 minutes, then double-click `Sync Pendant.command` as usual.
3. Send back: the folder `data/fixtures/` and the newest 3 files in `data/logs/`.

## Test B: Android phone

1. Open the link or file I send you on the Android phone and install the app (if asked, allow "Install unknown apps" for your browser or files app).
2. Open the app, allow Bluetooth and notifications when asked.
3. Tap **Connect**. The Bluetooth ("Nearby devices") and notification permission questions appear now, after you tap Connect, not when the app opens. Allow both. Wait until the log says connected, then tap **Sync**. Wait until the log says sync finished.
4. A small notification stays at the top of the phone while the app runs. Leave it alone, it is what keeps the connection alive. Ignore the **Replay fixture** button, it is only for me.
5. Samsung, Xiaomi, Huawei and OnePlus phones often shut apps down in the background. On these phones: Settings > Apps > this app > Battery, and set it to **Unrestricted**.
6. Press Home (do not force quit). Keep the phone plugged in, screen locked, near the Pendant overnight.
7. In the morning open the app and look at the log first. Then tap **Sync** and wait until the log says sync finished (this proves the connection still works). Then tap **Share Log** and send it to me.

## Test C: iPhone

1. Install **TestFlight** from the App Store, then open the invite link I send you and tap Install.
2. Open the app, allow Bluetooth and notifications.
3. Tap **Connect** and allow the Bluetooth question that appears after you tap it. Wait until the log says connected, then tap **Sync**. Wait until the log says sync finished. Ignore the **Replay fixture** button, it is only for me.
4. Press Home (swipe up gently). **Do not swipe the app away** in the app switcher: the iPhone will not wake a closed app. Plug in and leave the phone near the Pendant overnight.
5. In the morning open the app and look at the log first. Then tap **Sync**, wait until the log says sync finished, then tap **Share Log** and send it to me.
6. Do the iPhone test and the Android test on different nights.

## What to tell me with each result

- Send back the one log file from **Share Log**, nothing else is needed.
- Which phone (make and model) and its Android or iOS version (Settings > About phone / General > About), and which test.
- Anything that looked wrong (error text, a screenshot).
- Whether you had to tap anything to reconnect in the morning.

The app only reads from the Pendant. It cannot erase recordings, reset the device or change its settings.
