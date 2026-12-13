#!/bin/bash
# One-time setup: makes "Rememo App.command" open by itself every time you log in to this Mac,
# so syncing, uploading and freeing the Pendant start without anyone clicking anything.
cd "$(dirname "$0")" || exit 1
APP="$(pwd)/Rememo App.command"
chmod +x "$APP"
osascript <<OSA
tell application "System Events"
  if not (exists login item "Rememo App") then
    make login item at end with properties {path:"$APP", hidden:false, name:"Rememo App"}
  end if
end tell
OSA
if [ $? -eq 0 ]; then
  echo "Done. Rememo App will now open by itself when you log in."
  echo "To undo: System Settings > General > Login Items, remove 'Rememo App'."
else
  echo "Could not add it automatically. Do it by hand instead:"
  echo "System Settings > General > Login Items > + > pick 'Rememo App.command'."
fi
echo; read -n 1 -s -r -p "Press any key to close..."
