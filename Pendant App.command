#!/bin/bash
# Double-click this file in Finder to open the Pendant web interface.
cd "$(dirname "$0")"
source ./_bootstrap.sh

python3 -m pendant.cli gui || {
    echo ""
    echo "The app failed to start - see the message above."
    read -n 1 -s -r -p "Press any key to close..."
    exit 1
}
