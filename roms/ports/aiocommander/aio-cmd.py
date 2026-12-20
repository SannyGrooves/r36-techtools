#!/usr/bin/env python3
"""aio-cmd.py — Marauder serial client (architecture.md §1, development.md P3).

Sends one command line to the board's Marauder CLI over the serial port and
prints the reply, reading until the prompt/end-marker is seen or a timeout
elapses. Streams output as it arrives so long-running recon shows progress.

Run with `python3 -I`.
Usage: aio-cmd.py <port> <command> [args...]
       aio-cmd.py <port> --raw '<literal line to send>'

Options via environment (set from aio-commander.conf):
    AIO_BAUD          default 115200
    MARAUDER_PROMPT   end marker, default '>'
    AIO_CMD_TIMEOUT   overall read timeout seconds, default 20
"""
import os
import sys
import time


def main() -> int:
    if len(sys.argv) < 3:
        sys.stderr.write("usage: aio-cmd.py <port> <command> [args...]\n")
        return 2

    port = sys.argv[1]
    if sys.argv[2] == "--raw" and len(sys.argv) > 3:
        line = sys.argv[3]
    else:
        line = " ".join(sys.argv[2:])

    baud = int(os.environ.get("AIO_BAUD", "115200"))
    prompt = os.environ.get("MARAUDER_PROMPT", ">")
    timeout = float(os.environ.get("AIO_CMD_TIMEOUT", "20"))

    try:
        import serial  # pyserial
    except Exception:
        sys.stderr.write(
            "pyserial is not installed. Run: sudo apt install python3-serial\n")
        return 1

    try:
        with serial.Serial(port, baud, timeout=0.3) as s:
            time.sleep(0.2)
            s.reset_input_buffer()
            s.write((line + "\n").encode())
            s.flush()
            deadline = time.time() + timeout
            tail = ""
            got_any = False
            while time.time() < deadline:
                chunk = s.read(256)
                if not chunk:
                    # idle: if we've already seen output and the prompt, stop
                    if got_any and prompt and tail.rstrip().endswith(prompt):
                        break
                    continue
                got_any = True
                text = chunk.decode(errors="replace")
                sys.stdout.write(text)
                sys.stdout.flush()
                tail = (tail + text)[-256:]
                if prompt and prompt in text and tail.rstrip().endswith(prompt):
                    break
            if not got_any:
                sys.stderr.write("(no reply from the board before timeout)\n")
                return 1
    except Exception as e:  # noqa: BLE001 - surface the reason to the menu
        sys.stderr.write("serial error: %s\n" % e)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
