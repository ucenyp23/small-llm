#!/bin/sh
# MiniGPT - language model training (POSIX version of START.bat)

cd "$(dirname "$0")" || exit 1

VENV=".venv"
export PYTHONDONTWRITEBYTECODE=1

pause_and_exit() {
    echo
    printf 'Press Enter to exit...'
    read -r _
    exit "$1"
}

find_python() {
    for candidate in python3 python; do
        if command -v "$candidate" >/dev/null 2>&1 &&
           "$candidate" -c 'import sys; sys.exit(0 if sys.version_info[0] == 3 else 1)' >/dev/null 2>&1; then
            echo "$candidate"
            return 0
        fi
    done
    return 1
}

setup() {
    echo "First run on this computer: installing Python libraries (PyTorch)."
    echo "The download is about 200 MB and takes a few minutes. It is skipped next time."
    echo

    PY=$(find_python) || { echo "ERROR: Python 3 was not found."; return 1; }
    echo "Using Python: $PY"

    rm -rf "$VENV"
    "$PY" -m venv "$VENV" || { echo "ERROR: Could not create the environment in $VENV"; return 1; }

    "$VENV/bin/python" -m pip install --disable-pip-version-check --upgrade pip ||
        { echo "ERROR: Could not upgrade pip."; return 1; }

    "$VENV/bin/python" -m pip install --disable-pip-version-check -r src/pozadavky.txt ||
        { echo; echo "ERROR: Library installation failed. Is the computer connected to the internet?"; return 1; }

    echo "ok" > "$VENV/hotovo.txt"
    echo
    echo "Installation complete."
    echo
}

if [ ! -f "$VENV/hotovo.txt" ]; then
    setup || pause_and_exit 1
fi

"$VENV/bin/python" src/trenuj.py || pause_and_exit 1

echo
while :; do
    printf 'Do you want to try writing your own beginning of a text with the model? [Y/N]: '
    read -r ANSWER
    case "$ANSWER" in
        [Yy]) "$VENV/bin/python" src/generuj.py --posledni; break ;;
        [Nn]) break ;;
    esac
done

pause_and_exit 0
