"""Writes the generated test tracks of the autotest into datafiles/gmbeat_test: drums with a bass line at a known tempo.

    python tools/make_test_tracks.py

beat_120.wav   120 BPM, 22050 Hz mono 16-bit, 12 s; first kick at 0.25 s
beat_96.flac    96 BPM, 16000 Hz mono 16-bit, 12 s; first kick at 0.40 s (FLAC written here, verbatim frames: no encoder needed)

The noise comes from a fixed generator: the files are the same each time.
"""
import math, pathlib, struct

ROOT = pathlib.Path(__file__).resolve().parents[1]
OUT = ROOT / 'source/GMBeat_gml/datafiles/gmbeat_test'


def drums(bpm, rate, seconds, start):
    n = int(rate * seconds)
    x = [0.0] * n
    seed = 12345

    def noise():
        nonlocal seed
        seed = (seed * 1103515245 + 12345) & 0x7fffffff
        return seed / 0x3fffffff - 1.0

    beat = 60.0 / bpm
    k = 0
    while start + k * beat / 2 < seconds - 0.3:
        t0 = start + k * beat / 2
        i0 = int(round(t0 * rate))
        if k % 2 == 0:  # a beat: kick, and a snare on 2 and 4
            phase = 0.0
            for i in range(int(0.25 * rate)):
                t = i / rate
                f = 50 + 70 * math.exp(-t * 30)
                phase += 2 * math.pi * f / rate
                if i0 + i < n:
                    x[i0 + i] += 0.7 * math.exp(-t * 12) * math.sin(phase)
            if (k // 2) % 2 == 1:
                prev = 0.0
                for i in range(int(0.15 * rate)):
                    t = i / rate
                    v = noise()
                    if i0 + i < n:
                        x[i0 + i] += 0.35 * math.exp(-t * 25) * (v - prev * 0.5) + 0.2 * math.exp(-t * 30) * math.sin(2 * math.pi * 185 * t)
                    prev = v
        prev = 0.0  # a hat on every half beat
        for i in range(int(0.05 * rate)):
            t = i / rate
            v = noise()
            if i0 + i < n:
                x[i0 + i] += 0.18 * math.exp(-t * 90) * (v - prev)
            prev = v
        k += 1
    # a quiet bass note on each bar
    notes = [55.0, 55.0, 73.42, 65.41]
    bar = 4 * beat
    for b in range(int(seconds / bar) + 1):
        t0 = start + b * bar
        f = notes[b % 4]
        for i in range(int(min(bar, seconds - t0) * rate)):
            j = int(round(t0 * rate)) + i
            if 0 <= j < n:
                t = i / rate
                x[j] += 0.12 * math.exp(-t * 1.5) * math.sin(2 * math.pi * f * t)
    return [max(-32768, min(32767, int(round(v * 32767 * 0.8)))) for v in x]


def wav(path, s, rate):
    data = struct.pack('<%dh' % len(s), *s)
    head = b'RIFF' + struct.pack('<I', 36 + len(data)) + b'WAVEfmt ' + struct.pack('<IHHIIHH', 16, 1, 1, rate, rate * 2, 2, 16)
    path.write_bytes(head + b'data' + struct.pack('<I', len(data)) + data)


def crc8(b):
    c = 0
    for x in b:
        c ^= x
        for _ in range(8):
            c = ((c << 1) ^ 0x07) & 0xff if c & 0x80 else (c << 1) & 0xff
    return c


def crc16(b):
    c = 0
    for x in b:
        c ^= x << 8
        for _ in range(8):
            c = ((c << 1) ^ 0x8005) & 0xffff if c & 0x8000 else (c << 1) & 0xffff
    return c


def flac(path, s, rate):
    block = 4096
    info = struct.pack('>HH', block, block) + b'\0\0\0\0\0\0'
    v = (rate << 44) | (0 << 41) | (15 << 36) | len(s)  # rate 20 bits, channels-1 3, bits-1 5, samples 36
    info += v.to_bytes(8, 'big') + bytes(16)
    out = b'fLaC' + bytes([0x80 | 0]) + len(info).to_bytes(3, 'big') + info
    for f, at in enumerate(range(0, len(s), block)):
        part = s[at:at + block]
        head = bytes([0xFF, 0xF8])
        size_code = 12 if len(part) == block else 7
        head += bytes([(size_code << 4) | 0, (0 << 4) | (4 << 1)])
        head += chr(f).encode('utf-8')
        if size_code == 7:
            head += struct.pack('>H', len(part) - 1)
        head += bytes([crc8(head)])
        frame = head + bytes([0x02]) + struct.pack('>%dh' % len(part), *part)
        out += frame + struct.pack('>H', crc16(frame))
    path.write_bytes(out)


if __name__ == '__main__':
    OUT.mkdir(parents=True, exist_ok=True)
    wav(OUT / 'beat_120.wav', drums(120, 22050, 12, 0.25), 22050)
    flac(OUT / 'beat_96.flac', drums(96, 16000, 12, 0.40), 16000)
    for p in sorted(OUT.iterdir()):
        print(p.name, p.stat().st_size)
