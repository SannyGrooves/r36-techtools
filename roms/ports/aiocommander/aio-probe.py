#!/usr/bin/env python3
"""aio-probe.py — Marauder handshake probe (app-spec.md §2.2).

Opens the candidate serial port, sends a short side-effect-free command, and
classifies the reply:

    MARAUDER  a Marauder-shaped reply came back
    UNKNOWN   something answered, but not recognisably Marauder
    NONE      nothing answered / the port could not be opened

Run with `python3 -I` so a planted module on the path can't be imported.
Usage: aio-probe.py <port> [baud] [probe_cmd]

VERIFY on real hardware: capture one `picocom -b 115200 <port>` session, type
the probe command, and copy Marauder's actual banner/help text into SIGNATURES
below. Until then the match is a best-effort guess kept deliberately lenient —
any non-empty, non-garbled reply is treated as "answered" by the caller.
"""
import sys
import time

# Substrings (lower-cased) that identify a Marauder reply. Extend from the
# Marauder wiki Command Index / a real capture.
SIGNATURES = ("marauder", "scanap", "scansta", "sniff", "esp32")


def main() -> int:
    if len(sys.argv) < 2:
        print("NONE")
        return 0
    port = sys.argv[1]
    baud = int(sys.argv[2]) if len(sys.argv) > 2 else 115200
    cmd = sys.argv[3] if len(sys.argv) > 3 else "help"

    try:
        import serial  # pyserial
    except Exception:
        # No pyserial available: we cannot confirm. Report UNKNOWN so the caller
        # shows the ambiguous dialog rather than silently dropping to the Deck.
        print("UNKNOWN")
        return 0

    try:
        with serial.Serial(port, baud, timeout=0.3) as s:
            time.sleep(0.3)
            s.reset_input_buffer()
            s.write((cmd + "\n").encode())
            deadline = time.time() + 1.5
            buf = ""
            while time.time() < deadline:
                chunk = s.read(256)
                if chunk:
                    buf += chunk.decode(errors="replace")
    except Exception:
        print("NONE")
        return 0

    low = buf.lower()
    if any(sig in low for sig in SIGNATURES):
        print("MARAUDER")
    elif buf.strip():
        print("UNKNOWN")
    else:
        print("NONE")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
