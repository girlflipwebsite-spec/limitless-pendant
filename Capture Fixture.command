#!/bin/bash
# Double-click this file in Finder to make the "test recording" capture.
# It walks you through 3 steps and ends with ONE zip file on the Desktop to send back.
# Safe: it only listens to the Pendant, it never changes anything on it.
cd "$(dirname "$0")"

source ./_bootstrap.sh

WAIT_SECONDS="${CAPTURE_WAIT_SECONDS:-120}"

stop_here() {
    echo ""
    echo "Stopped. Nothing is wrong with your Pendant. Please take a screenshot of this"
    echo "window and send it to me."
    read -n 1 -s -r -p "Press any key to close..."
    exit 1
}

echo "=============================================================="
echo " Rememo test capture"
echo "=============================================================="
echo ""
echo "Before we start:"
echo "  - Wear or hold the Pendant, and tap it so it is awake."
echo "  - Close the official Limitless app on your phone (swipe it away)."
echo ""
read -r -p "Ready? Press Enter to start step 1 of 3... "

echo ""
echo "--- Step 1 of 3: normal sync (so older recordings are not included) ---"
# Make sure an old PENDANT_CAPTURE setting cannot turn capturing on here.
if ! env -u PENDANT_CAPTURE python3 -m pendant.cli sync; then
    stop_here
fi

echo ""
echo "--- Step 2 of 3: make the test recording ---"
echo ""
echo "  a) Turn Bluetooth OFF on your phone (Settings > Bluetooth)."
echo "  b) Tap the Pendant, then read this out loud, normal volume, about one minute:"
echo ""
echo "     \"This is a test recording for Rememo AI. Today is $(date '+%B %-d')."
echo "      One, two, three, four, five."
echo "      The quick brown fox jumps over the lazy dog.\""
echo ""
echo "     (Please do not say anything private.)"
echo ""
read -r -p "When you have finished reading, press Enter... "
echo ""
echo "Waiting ${WAIT_SECONDS} seconds so the Pendant can save it. Please keep the phone's"
echo "Bluetooth OFF and stay near the Mac."
remaining="$WAIT_SECONDS"
while [ "$remaining" -gt 0 ]; do
    printf "\r  %3d seconds left... " "$remaining"
    sleep 1
    remaining=$((remaining - 1))
done
printf "\r  done.                    \n"

echo ""
echo "--- Step 3 of 3: capture ---"
if ! python3 -m pendant.cli sync --capture; then
    stop_here
fi

echo ""
echo "Packing the file to send back..."
if ! python3 -m pendant.cli pack-fixture --reveal; then
    stop_here
fi

echo ""
echo "All done. Now please:"
echo "  1) Turn Bluetooth back ON on your phone."
echo "  2) Send me the zip file called rememo-test-A-... (it is selected in Finder"
echo "     and also on your Desktop)."
read -n 1 -s -r -p "Press any key to close..."
