#!/usr/bin/env -S uv run --script
# /// script
# requires-python = ">=3.10"
# dependencies = ["shapely>=2", "pyproj>=3.6"]
# ///
"""Build assets/drzavna_meja.bin: the Slovenian state border as real geometry,
every surveyed vertex, for the "Državna meja" map overlay.

Source: the outer line of the statistical regions in the GURS register of
spatial units (layer pregledovalnik:rpe_statisticne_regije on
prostor.zgs.gov.si, 1 cm coordinates, CC-BY 4.0). That line also follows the
coast, which is not a border, so the stretch between the Dragonja mouth and
the Italian border at Lazaret is cut out: one open line remains. The register
has no border at sea.

Format: the `poly` blob of parcels.sqlite (see README) with a single part.

Usage: ./build_border.py [../../assets/drzavna_meja.bin]
"""
import json
import math
import struct
import sys
import urllib.request
from pathlib import Path

from pyproj import Transformer
from shapely import make_valid, unary_union
from shapely.geometry import shape

URL = ("https://prostor.zgs.gov.si/geoserver/wfs?service=WFS&version=2.0.0"
       "&request=GetFeature&typeNames=pregledovalnik:rpe_statisticne_regije"
       "&outputFormat=application/json&srsName=EPSG:3794")

# Ends of the land border on the coast, EPSG:3794.
DRAGONJA = (389420, 38580)
LAZARET = (400354, 51327)
MAX_END_SHIFT = 50  # metres; more means the register's line has changed


def nearest(pts, target):
    i = min(range(len(pts)), key=lambda i: math.dist(pts[i], target))
    if math.dist(pts[i], target) > MAX_END_SHIFT:
        sys.exit(f"no border vertex near {target}, check the coast ends")
    return i


def main():
    out = Path(sys.argv[1]) if len(sys.argv) > 1 else (
        Path(__file__).resolve().parents[2] / "assets" / "drzavna_meja.bin")
    req = urllib.request.Request(URL, headers={"User-Agent": "gozdar-data-build/1.0"})
    with urllib.request.urlopen(req, timeout=300) as r:
        features = json.load(r)["features"]
    if len(features) != 12:
        sys.exit(f"expected 12 regions, got {len(features)}")
    land = unary_union([make_valid(shape(f["geometry"])) for f in features])
    ring = list(max(getattr(land, "geoms", [land]), key=lambda p: p.area)
                .exterior.coords)[:-1]

    # Of the two ways between the ends the land border is the longer one.
    a, b = sorted((nearest(ring, DRAGONJA), nearest(ring, LAZARET)))
    ways = [ring[a:b + 1], ring[b:] + ring[:a + 1]]
    line = max(ways, key=lambda w: sum(map(math.dist, w, w[1:])))
    km = sum(map(math.dist, line, line[1:])) / 1000

    to_wgs = Transformer.from_crs(3794, 4326, always_xy=True)
    lons, lats = to_wgs.transform(*zip(*line))
    pts = [(round(x * 1e7), round(y * 1e7)) for x, y in zip(lons, lats)]
    blob = struct.pack("<BII", 1, 1, len(pts))
    blob += b"".join(struct.pack("<ii", *p) for p in pts)
    out.write_bytes(blob)
    print(f"{len(pts)} points, {km:.0f} km, {len(blob) // 1024} KB -> {out}")


if __name__ == "__main__":
    main()
