#!/usr/bin/env python3
"""Type clipboard text with human-like timing, typos, and mini-revisions."""

import random
import subprocess
import sys
import time

START_DELAY_SECONDS = 3.0
TARGET_WPM = 75.0
BASE_KEY_DELAY = 60.0 / (TARGET_WPM * 5.0)
TYPO_CHANCE = 0.03
OVERSHOOT_CHANCE = 0.50
REVISION_CHANCE = 0.04
MIN_REVISION_WORD_LEN = 3
MAX_REVISION_WORD_LEN = 12

# Lowercase US QWERTY neighbours for realistic adjacent-key typos.
QWERTY_ADJACENT = {
    "a": "qwsz",
    "b": "vghn",
    "c": "xdfv",
    "d": "erfcxs",
    "e": "wrsd",
    "f": "rtgvcd",
    "g": "tyhbvf",
    "h": "yujnbg",
    "i": "uojk",
    "j": "uikmnh",
    "k": "iolmj",
    "l": "opk",
    "m": "njk",
    "n": "bhjm",
    "o": "iplk",
    "p": "ol",
    "q": "wa",
    "r": "etdf",
    "s": "wedxza",
    "t": "ryfg",
    "u": "yihj",
    "v": "cfgb",
    "w": "qesa",
    "x": "zsdc",
    "y": "tugh",
    "z": "asx",
}


def key_delay() -> float:
    """Right-skewed triangular delay with mean equal to BASE_KEY_DELAY."""
    return random.triangular(
        BASE_KEY_DELAY * 0.55,
        BASE_KEY_DELAY * 1.55,
        BASE_KEY_DELAY * 0.90,
    )


def pause_after(ch: str) -> float:
    """Return an extra natural pause duration after punctuation or whitespace."""
    if ch == "\n":
        return random.triangular(0.35, 0.90, 0.55)
    if ch in ".!?":
        return random.triangular(0.28, 0.68, 0.42)
    if ch in ",;:":
        return random.triangular(0.14, 0.36, 0.22)
    if ch == " ":
        return random.triangular(0.06, 0.20, 0.10)
    return 0.0


def press_key(key_name: str) -> None:
    subprocess.run(["wtype", "-k", key_name], check=True)


def type_char(ch: str) -> None:
    if ch == "\n":
        press_key("Return")
    elif ch == "\t":
        press_key("Tab")
    elif ch == " ":
        press_key("space")
    else:
        subprocess.run(["wtype", "--", ch], check=True)


def backspace(count: int) -> None:
    for _ in range(count):
        press_key("BackSpace")
        time.sleep(random.triangular(0.07, 0.14, 0.10))


def adjacent_typo(ch: str) -> str:
    neighbours = QWERTY_ADJACENT[ch.lower()]
    wrong = random.choice(neighbours)
    return wrong.upper() if ch.isupper() else wrong


def type_text(text: str) -> None:
    current_word: list[str] = []
    # Disable revisions once non-ASCII letters appear in the current word so
    # backspace counts always match the exact characters typed.
    word_is_plain_ascii = True

    for i, ch in enumerate(text):
        if (
            ch == " "
            and word_is_plain_ascii
            and MIN_REVISION_WORD_LEN <= len(current_word) <= MAX_REVISION_WORD_LEN
            and random.random() < REVISION_CHANCE
        ):
            time.sleep(random.triangular(0.22, 0.55, 0.35))
            backspace(len(current_word))
            time.sleep(random.triangular(0.12, 0.28, 0.18))
            for retyped in current_word:
                type_char(retyped)
                time.sleep(key_delay())

        is_ascii_alpha = ch.isascii() and ch.isalpha()
        if is_ascii_alpha:
            current_word.append(ch)
        elif ch.isspace():
            current_word.clear()
            word_is_plain_ascii = True
        else:
            word_is_plain_ascii = False

        if (
            is_ascii_alpha
            and ch.lower() in QWERTY_ADJACENT
            and random.random() < TYPO_CHANCE
        ):
            wrong = adjacent_typo(ch)
            type_char(wrong)
            time.sleep(key_delay())

            # Never overshoot newlines or tabs, which could submit a form early.
            overshot = (
                i + 1 < len(text)
                and text[i + 1] not in ("\n", "\t")
                and random.random() < OVERSHOOT_CHANCE
            )
            if overshot:
                type_char(text[i + 1])
                time.sleep(key_delay())

            time.sleep(random.triangular(0.15, 0.38, 0.24))
            backspace(2 if overshot else 1)
            time.sleep(random.triangular(0.06, 0.15, 0.10))

        type_char(ch)
        time.sleep(key_delay() + pause_after(ch))


def read_clipboard() -> str:
    result = subprocess.run(
        ["wl-paste", "--no-newline"],
        check=True,
        capture_output=True,
        text=True,
    )
    return result.stdout.replace("\r\n", "\n").replace("\r", "\n")


def main() -> int:
    try:
        text = read_clipboard()
    except FileNotFoundError as exc:
        print(f"humantype: missing command: {exc.filename}", file=sys.stderr)
        return 1
    except subprocess.CalledProcessError as exc:
        detail = exc.stderr.strip() if exc.stderr else "failed to read clipboard"
        print(f"humantype: {detail}", file=sys.stderr)
        return 1

    if not text:
        print("humantype: clipboard is empty", file=sys.stderr)
        return 1

    print(
        f"humantype: waiting {START_DELAY_SECONDS:g} s before typing "
        f"({len(text)} chars); stop with Mod+Ctrl+Escape",
        file=sys.stderr,
        flush=True,
    )
    try:
        time.sleep(START_DELAY_SECONDS)
        type_text(text)
    except KeyboardInterrupt:
        print("\nhumantype: cancelled", file=sys.stderr)
        return 130
    except FileNotFoundError as exc:
        print(f"humantype: missing command: {exc.filename}", file=sys.stderr)
        return 1
    except subprocess.CalledProcessError as exc:
        print(f"humantype: wtype exited with status {exc.returncode}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
