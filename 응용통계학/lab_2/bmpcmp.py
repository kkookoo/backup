#!/usr/bin/env python3
import sys
from PIL import Image
U = "usage: bmpcmp.py A.bmp B.bmp [--tol N] [--ratio F] [-v]"
def m(v):
    t, r, q, a, o, i = 0, 0.0, 0, [], v[1:], 0
    try:
        while i < len(o):
            s = o[i]
            if s == "--tol": i += 1; t = int(o[i])
            elif s == "--ratio": i += 1; r = float(o[i])
            elif s in ("-v", "--verbose"): q = 1
            elif s[:1] == "-": raise ValueError(s)
            else: a.append(s)
            i += 1
    except (IndexError, ValueError) as e:
        print("bmpcmp: %s" % e, file=sys.stderr); print(U, file=sys.stderr); return 2
    if len(a) != 2:
        print(U, file=sys.stderr); return 2
    try:
        x = Image.open(a[0]).convert("RGB"); y = Image.open(a[1]).convert("RGB")
    except Exception as e:
        print("bmpcmp: %s" % e, file=sys.stderr); return 2
    if x.size != y.size:
        print("bmpcmp: 크기가 다름 %s %s vs %s %s" % (a[0], x.size, a[1], y.size)); return 1
    p, w, c = x.tobytes(), y.tobytes(), 0
    for j in range(0, len(p), 3):
        if abs(p[j]-w[j]) > t or abs(p[j+1]-w[j+1]) > t or abs(p[j+2]-w[j+2]) > t: c += 1
    n = len(p) // 3; f = c / n
    if f <= r:
        if q: print("bmpcmp: 같음 (다른 픽셀 %d/%d, %.4f%%)" % (c, n, 100*f))
        return 0
    print("bmpcmp: 다름 %s %s — 다른 픽셀 %d/%d (%.4f%%)" % (a[0], a[1], c, n, 100*f)); return 1
if __name__ == "__main__":
    sys.exit(m(sys.argv))
