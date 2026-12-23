# Offline parcels — `parcels.sqlite` converter

Converts the GURS **Kataster nepremičnin – Parcele** shapefile into a compact,
offline-queryable SQLite database for the app. Mirrors the design of the
existing `owners.sqlite` (a `meta` table, per-row bounding boxes, optional
R-tree), so the on-device `ParcelLookupService` can reuse the same patterns.

## Setup

None. The script is a [PEP 723](https://peps.python.org/pep-0723/) single-file
script — its dependencies are declared in the header and resolved on the fly by
[`uv`](https://docs.astral.sh/uv/). No venv, no `pip install`.

```bash
cd tools/parcels
./convert.py inspect /path/to/PARCELE.shp     # shebang runs `uv run --script`
# or explicitly:
uv run --script convert.py inspect /path/to/PARCELE.shp
```

## 0. Download the whole-Slovenia shapefile

```bash
./fetch_slo_parcels.sh work/slo     # ~1.5 GB from the JGP portal, extracts to work/slo/shp/
```

JGP group 122 (parcele), composite product 25 ("Parcele za območje Slovenije",
filter `DRZAVA=1`). The package is refreshed weekly; the date in the nested zip
name (`KN_SLO_PARCELE_SLO_parcele_<YYYYMMDD>.zip`) is the data date to pass as
`--date` below. The product's `compositeProductResultTimestamp` at
`.../groups/122/composite-products` tells you if there is a newer build.

## 1. Inspect the shapefile (map the columns)

The GURS attribute names have changed between releases, so check first:

```bash
./convert.py inspect /path/to/PARCELE.shp
```

It prints the geometry type, feature count, every field, an auto-detected
column mapping, and a few sample records. If the auto-detected KO / parcel /
area / owner fields look wrong, pass them explicitly in step 2.

## 2. Build the database

```bash
./convert.py build /path/to/PARCELE.shp -o parcels.sqlite \
    --source "GURS KN parcele" --date 2026-05-31
# override fields if needed (defaults match SI.GURS.KN:PARCELE):
#   --ko-field KO_ID --parc-field ST_PARCELE --area-field POVRSINA --eid-field EID_PARCELA
```

The geometry is reprojected from **EPSG:3794** (D96/TM) to **WGS84** and stored
as a small binary blob. The whole-Slovenia file streams, so memory stays flat.

## Mapping to the GURS `SI.GURS.KN:PARCELE` layer

| app column | GURS field    | notes                                          |
|------------|---------------|------------------------------------------------|
| `sifko`    | `KO_ID`       | cadastral municipality (matches owners.sqlite) |
| `parcela`  | `ST_PARCELE`  | composed parcel number, e.g. `1287/3`          |
| `area`     | `POVRSINA`    | m²                                             |
| `eid`      | `EID_PARCELA` | stable unique parcel key (owner-join key)      |
| geometry   | `GEOM`        | polygon, reprojected 3794 → WGS84              |

**Owners are intentionally not stored here.** PARCELE has no owner attribute —
owners (legal persons only) live in separate GURS tables (`OSEBE_PAR`, joined via
`IMETNIKI_LASTNISTVA_PAR` on `EID_PARCELA`). The app already resolves owners
offline from its `owners.sqlite` via `OwnerLookupService`, keyed on
(`sifko`, `parcela`). So `parcels.sqlite` (geometry) + `owners.sqlite` (owners)
together give the fully-offline experience.

> Verify after `inspect`: `KO_ID` sample values should be the 4-digit KO numbers
> (e.g. `1651` = BABNO POLJE) that `owners.sqlite` uses, and `ST_PARCELE` should
> look like `1287/3`. If `KO_ID` is a surrogate id instead of the KO šifra, say
> so — the lookup join would then need an extra KO mapping.

## Output schema

```sql
meta(k, v)                  -- schema, rows, crs=wgs84, blob_version, source, date, has_rtree
parcels(
  id, sifko, parcela, area, eid,
  min_lat, max_lat, min_lon, max_lon,
  poly BLOB
)
idx_parcels_ko  ON parcels(sifko, parcela)
idx_parcels_eid ON parcels(eid)
parcels_rtree   -- rtree(id, min_lon, max_lon, min_lat, max_lat), when available
```

### `poly` blob layout (little-endian) — keep in sync with the Dart decoder

```
u8   version (= 1)
u32  ringCount
repeat ringCount times:
  u32  pointCount
  repeat pointCount times:
    i32  lon_e7   (round(lon * 1e7))
    i32  lat_e7   (round(lat * 1e7))
```

`lon = lon_e7 / 1e7` gives ~1 cm precision. Rings are stored in shapefile order
(exterior + any interior rings); the renderer draws each as an outline.

## 3. Split by statistical region (recommended for delivery)

The whole-Slovenia DB is ~1.6 GB. Split it into the 12 statistical regions so
the app downloads only the user's region (39–219 MB each):

```bash
# regije.geojson also holds the Croatian counties; keep the 12 Slovenian ones
jq -c '.features |= map(select(.properties.area > 0))' regije.geojson > work/regije_si.geojson
./convert.py build work/slo/shp/KN_SLO_PARCELE_SLO_PARCELE_poligon.shp -o work/regions \
  --eid-field EID_PARCEL --source "GURS KN parcele (SLO)" --date 2026-11-21 \
  --regions work/regije_si.geojson
```

Do not pass `regije.geojson` itself: with the Croatian counties in it, about
11,000 Slovenian parcels along the border land in Croatian-named files. The
log must end with `(12 regions)`.

(`--eid-field EID_PARCEL` is needed because the DBF truncates `EID_PARCELA` to
10 characters and the auto-detection would otherwise pick `FEATUREID`.)

- `regije.geojson` = Slovenia's 12 statistical regions (GURS RPE 2020, CC-BY),
  from sledilnik `statistical-regions-gurs-simplified.geojson`, plus the
  Croatian counties from `convert_hr.py` (`area` 0). Tracked in repo.
- Each parcel is assigned by its viewport-centre to the containing region; whole
  KOs stay together (first parcel of a KO fixes the region) and a nearest-region
  fallback covers border gaps in the simplified boundaries (→ 0 unassigned).
- Output: `work/regions/parcels-<slug>.sqlite` ×12, each carrying `meta.region`.

## 4. Upload to R2 + manifest

Generate a `regions.json` manifest (region → file, bytes, rows) and upload
everything to the `gozdar-kataster` R2 bucket (served at
`https://gozdar-kataster.dz0ny.dev`). Use **rclone** — `wrangler r2 object put`
caps at ~300 MiB (single PUT, no multipart):

```bash
./manifest.py work/regions -o work/regions/regions.json \
    --public-owners work/public_owners.sqlite \
    --addresses work/addresses.sqlite \
    --extra work/vlake.bin work/public_owners_hr.sqlite \
            owners.sqlite.aes=owners.sqlite.enc   # reads each DB's meta
rclone copy work/regions/ cloudflare:gozdar-kataster/ \
  --transfers 4 --s3-chunk-size 64M --s3-upload-concurrency 4
# owners DB:
rclone copyto owners.sqlite cloudflare:gozdar-kataster/owners.sqlite \
  --s3-chunk-size 64M
```

The manifest lists the SHA-256 of every file under `sha256`. Phones copy the
files from each other over plain HTTP, and the app accepts such a copy only
when its hash equals the one in the manifest. A file that is not listed, or
any file on a phone that has no manifest and no network, is accepted
unchecked. So give every file that is on R2 to `manifest.py`
(`--extra` for the ones without their own option; `NAME=PATH` when the app
keeps the file under another name), and generate the manifest again after any
of them changes.

`--place-search-url URL` makes the app send its OpenStreetMap place search to
another Nominatim-compatible server, and `--place-search-url ''` switches the
search off, both without an app update. Without it the app asks the public
Nominatim. Repeat the option each time the manifest is generated.

The `cloudflare:` rclone remote (S3/Cloudflare provider) holds the R2 API
credentials — it lives in the local rclone config, **never in this repo**.

Without rclone, a logged-in `wrangler` works for the region DBs (each is under
the ~300 MiB single-PUT cap). Upload the DBs first and `regions.json` last so no
client ever sees a manifest pointing at a file that is not there yet:

```bash
for f in work/regions/parcels-*.sqlite; do
  bunx wrangler r2 object put "gozdar-kataster/$(basename "$f")" --file "$f" --remote
done
bunx wrangler r2 object put gozdar-kataster/regions.json --file work/regions/regions.json \
  --content-type application/json --remote
```

## 4b. Encrypt the owners DB (transport encryption)

The owners database is served **AES-256 encrypted** and decrypted in the app
after download (the plaintext only lands on-device, never on R2/in transit). You
choose the password — it never goes through the build host or this repo.

```bash
./encrypt_db.py owners.sqlite owners.sqlite.enc      # prompts for a password
rclone copyto owners.sqlite.enc cloudflare:gozdar-kataster/owners.sqlite.enc
```

The app downloads `owners.sqlite.enc`, asks for the same password, and
stream-decrypts it on the fly (`lib/services/aes_file_decryptor.dart`). Format:
magic `GZDRAES1` + salt(16) + iv(16) + AES-256-CBC/PKCS7; key =
PBKDF2-HMAC-SHA256(password, salt, 120000, 32). Cross-language compatibility is
covered by `test/services/aes_file_decryptor_test.dart`.

> Parcels region DBs are **not** encrypted (public cadastral geometry); only the
> owners DB is.

## State border — `assets/drzavna_meja.bin`

`build_border.py` writes the state border the app bundles and draws as the
"Državna meja" overlay: every vertex of the outer line of the GURS regions,
without the coast, in the `poly` blob layout above. Run it again only when the
register's border changes.

## 4c. Addresses (house numbers) — `addresses.sqlite`

`build_addresses.py` turns the GURS **Register prostorskih enot / naslovi**
(CC-BY 4.0) into `addresses.sqlite`: every Slovenian house number with its
WGS84 point, street, settlement, post office and building MID. The app's
`AddressLookupService` downloads it from R2 on first start (like
`public_owners.sqlite`) and the parcel search then answers "Poljska ulica 15"
or "Babno Polje 12" offline.

The JGP portal (`ipi.eprostor.gov.si`) answers 403 to non-browser clients from
some networks, so the script reads the weekly mirror
[stefanb/gurs-rpe](https://github.com/stefanb/gurs-rpe) by default:

```bash
./build_addresses.py -o work/addresses.sqlite --names-date 2024-02-21
# or from the raw JGP CSVs when the portal is reachable:
#   --hs KN_SLO_NASLOVI_HS_naslovi_hs_<date>.csv  (reprojected to WGS84, see the mirror's Makefile)
```

Join: the house numbers carry new GURS EIDs, the name tables old MIDs; the EID
embeds the MID (`1103 00000 10116309 9` = prefix, pad, MID, check digit), so
`MID = int(EID[:-1]) % 10**8`. The mirror regenerates the name tables
(`NA/UL/PT/OB.csv`) only by hand — they date from 2024-02, while `HS.csv` is
weekly. A house on a street the names do not know (≈180 of 580k) keeps
`street_id NULL` and shows as "<settlement> <number>". Record the names' date
with `--names-date`; the newest house-number change lands in `meta.date`.

Upload next to the regions and describe it in the manifest:

```bash
rclone copyto work/addresses.sqlite cloudflare:gozdar-kataster/addresses.sqlite
./manifest.py work/regions -o work/regions/regions.json \
  --public-owners work/public_owners.sqlite --addresses work/addresses.sqlite
```

Installed apps compare `addresses.built` with their copy's `meta.built`
(`KatasterUpdateService`) and offer the refresh on the about screen.

## 5. In-app download

The about/developer screen downloads these straight from R2 into app storage:

- **Owners**: `OwnerLookupService.downloadAndOpen($base/owners.sqlite)`.
- **Parcels**: region picker reads `$base/regions.json`
  (`ParcelLookupService.fetchRegions`) and downloads the chosen
  `parcels-<slug>.sqlite` via `ParcelLookupService.downloadAndOpen`.

Both stream to a `.part` file and only swap the live DB in on success. A `.src`
marker records provenance (`imported` vs `downloaded`) so the dev panel can wipe
selectively. Owners are resolved from `owners.sqlite`; geometry from the region
DB — together they make the kataster fully offline.

## Notes

- **Privacy**: only **legal-person** (pravne osebe) owners are public in this
  dataset; natural-person owners are absent. Don't ship anything else.
- **Updates**: GURS refreshes weekly — re-run steps 0, 3, 4 (and
  `fetch_public_owners.py` + `build_public_owners.py` for `public_owners.sqlite`,
  `build_addresses.py` for `addresses.sqlite`),
  bump the `--date`, re-upload, and upload `regions.json` last. Ship date-stamped
  data. Installed apps only download a file when it is missing locally, so users
  pick up a new build by re-downloading from the about screen / region picker.
