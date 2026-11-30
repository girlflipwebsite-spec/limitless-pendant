#!/bin/bash
# Sourced by the .command launchers. Makes sure a working .venv exists
# (Python 3.11-3.13 + dependencies + libopus) before anything runs.
# Safe to run repeatedly: does nothing once setup is complete.

pause_and_exit() {
    echo ""
    read -n 1 -s -r -p "Press any key to close..."
    exit 1
}

# Clear the "downloaded from the internet" flag (harmless if absent).
xattr -dr com.apple.quarantine . 2>/dev/null

# Homebrew isn't on PATH inside Finder-launched shells by default.
for b in /opt/homebrew/bin /usr/local/bin; do
    [ -d "$b" ] && PATH="$b:$PATH"
done

find_python() {
    for p in python3.12 python3.13 python3.11 python3; do
        if command -v "$p" >/dev/null 2>&1; then
            if "$p" -c 'import sys; sys.exit(0 if (3,11)<=sys.version_info[:2]<=(3,13) else 1)' 2>/dev/null; then
                command -v "$p"; return 0
            fi
        fi
    done
    return 1
}

# Rebuild the venv if it was made with an unsupported Python.
if [ -x ".venv/bin/python3" ]; then
    if ! .venv/bin/python3 -c 'import sys; sys.exit(0 if (3,11)<=sys.version_info[:2]<=(3,13) else 1)' 2>/dev/null; then
        echo "Existing .venv uses an unsupported Python - rebuilding it."
        rm -rf .venv
    fi
fi

if [ ! -x ".venv/bin/python3" ]; then
    PY=$(find_python)
    if [ -z "$PY" ]; then
        if command -v brew >/dev/null 2>&1; then
            echo "Python 3.11-3.13 not found - installing Python 3.12 with Homebrew..."
            brew install python@3.12 || pause_and_exit
            PY=$(find_python)
        fi
    fi
    if [ -z "$PY" ]; then
        echo "Python 3.11, 3.12 or 3.13 is required but was not found."
        echo "Install Python 3.12 from https://www.python.org/downloads/ and"
        echo "then double-click this file again."
        pause_and_exit
    fi
    echo "First-time setup (this takes a few minutes, once only)..."
    "$PY" -m venv .venv || pause_and_exit
fi

source .venv/bin/activate

if ! python3 -c 'import flask, bleak, click, google.protobuf, faster_whisper, opuslib' >/dev/null 2>&1; then
    # opuslib needs the libopus system library at import time.
    if ! ls /opt/homebrew/lib/libopus*.dylib /usr/local/lib/libopus*.dylib >/dev/null 2>&1; then
        if command -v brew >/dev/null 2>&1; then
            echo "Installing the Opus audio library..."
            brew install opus || pause_and_exit
        else
            echo "The Opus audio library is missing and Homebrew isn't installed."
            echo "Install Homebrew from https://brew.sh, then double-click this file again."
            pause_and_exit
        fi
    fi
    echo "Installing Python packages..."
    python3 -m pip install --upgrade pip >/dev/null 2>&1
    python3 -m pip install -r requirements.txt || { echo "Package install failed - see above."; pause_and_exit; }
fi
