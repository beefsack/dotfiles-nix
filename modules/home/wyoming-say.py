#!/usr/bin/env python3
"""Speak text via the local wyoming-piper server (see modules/nixos/tts.nix)."""

import argparse
import asyncio
import subprocess
import sys
import tempfile
import wave
from pathlib import Path

from wyoming.audio import AudioChunk, AudioStart, AudioStop
from wyoming.client import AsyncClient
from wyoming.tts import Synthesize

DEFAULT_URI = "tcp://127.0.0.1:10200"


def ensure_terminated(text: str) -> str:
    # Piper drops unterminated final words; a closing "." fixes it.
    text = text.strip()
    if text and text[-1] not in ".!?":
        text += "."
    return text


async def synthesise(text: str, uri: str) -> tuple[tuple[int, int, int], bytes]:
    client = AsyncClient.from_uri(uri)
    await client.connect()
    try:
        await client.write_event(Synthesize(text=text).event())
        fmt: tuple[int, int, int] | None = None
        chunks: list[bytes] = []
        while True:
            event = await client.read_event()
            if event is None or AudioStop.is_type(event.type):
                break
            if AudioStart.is_type(event.type):
                start = AudioStart.from_event(event)
                fmt = (start.rate, start.width, start.channels)
            elif AudioChunk.is_type(event.type):
                chunk = AudioChunk.from_event(event)
                if fmt is None:
                    fmt = (chunk.rate, chunk.width, chunk.channels)
                chunks.append(chunk.audio)
    finally:
        await client.disconnect()
    if fmt is None:
        raise RuntimeError("server returned no audio")
    return fmt, b"".join(chunks)


def write_wav(path: Path, fmt: tuple[int, int, int], data: bytes) -> None:
    rate, width, channels = fmt
    with wave.open(str(path), "wb") as wav:
        wav.setnchannels(channels)
        wav.setsampwidth(width)
        wav.setframerate(rate)
        wav.writeframes(data)


def main() -> int:
    parser = argparse.ArgumentParser(description="Speak text via wyoming-piper.")
    parser.add_argument(
        "text", nargs="*", help="Text to speak (reads stdin if omitted)"
    )
    parser.add_argument(
        "-o",
        "--output-file",
        help="Write WAV to this file instead of playing it",
    )
    parser.add_argument(
        "--uri", default=DEFAULT_URI, help=f"Wyoming URI (default: {DEFAULT_URI})"
    )
    args = parser.parse_args()

    text = " ".join(args.text).strip() or sys.stdin.read().strip()
    if not text:
        parser.error("no text given")
    text = ensure_terminated(text)

    try:
        fmt, data = asyncio.run(synthesise(text, args.uri))
    except Exception as error:
        print(f"say: {error}", file=sys.stderr)
        return 1

    if args.output_file:
        write_wav(Path(args.output_file), fmt, data)
        return 0

    with tempfile.NamedTemporaryFile(suffix=".wav", delete=False) as tmp:
        tmp_path = Path(tmp.name)
    try:
        write_wav(tmp_path, fmt, data)
        return subprocess.run(["pw-play", str(tmp_path)]).returncode
    finally:
        tmp_path.unlink(missing_ok=True)


if __name__ == "__main__":
    sys.exit(main())
