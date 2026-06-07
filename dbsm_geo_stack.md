# DBSM Geo Stack — Setup Guide

A local geospatial web stack serving PostGIS building data via OGC-compliant APIs and vector tiles, with a browser-based map viewer.

---

## Architecture

```
Browser (localhost:8080)
  │
  ├── pygeoapi (localhost:5000)   →  OGC API Features/Records  →  PostGIS (localhost:5432)
  │                                                                  database: dbsm
  └── pg_tileserv (localhost:7800) →  Vector tiles (MVT)       →  PostGIS (localhost:5432)
```

Both services read directly from the same PostGIS database — no data duplication.

---

## Components

| Component | Version | Role |
|---|---|---|
| pygeoapi | 0.21.0 | OGC API Features/Records server |
| pg_tileserv | 1.0.11 | Vector tile (MVT) server |
| MapLibre GL JS | 3.6.2 | Browser map renderer |
| PostgreSQL/PostGIS | — | Backend database (`dbsm`) |
| Python / conda env | 3.11 | Runtime for pygeoapi |

---

## Environment Setup

### Create the conda environment (Windows, mamba)

```powershell
mamba create -n pygeoapi python=3.11 -c conda-forge -y
mamba activate pygeoapi
```

### Install pygeoapi and dependencies

```powershell
pip install pygeoapi flask-cors pygeofilter
mamba install -c conda-forge psycopg2 sqlalchemy geoalchemy2 shapely -y
```

---

## pygeoapi Configuration

Config file location: `%USERPROFILE%\PythonProjects\pygeoapi-project\my-config.yml`

### Server block

```yaml
server:
    bind:
        host: 0.0.0.0
        port: 5000
    url: http://localhost:5000
    mimetype: application/json; charset=UTF-8
    encoding: utf-8
    language: en-US
    cors: true
    pretty_print: true
    limit: 10
```

> `cors: true` requires `flask-cors` to be installed. Restart pygeoapi after installing it.

### Shared connection anchor

Use a YAML anchor to avoid repeating connection details for every collection:

```yaml
x-postgresql-connection: &pg_conn
    host: localhost
    port: 5432
    dbname: dbsm
    user: postgres
    password: your_password
    schema: public
```

To override the schema for a different collection:

```yaml
x-eubucco-connection: &eubucco_conn
    <<: *pg_conn
    schema: eubucco
```

### Feature collection (spatial table)

```yaml
resources:
    dbsm_malta:
        type: collection
        title: Malta buildings
        description: Malta building footprints
        keywords:
            - buildings
        links: []
        extents:
            spatial:
                bbox: [14.18, 35.80, 14.58, 36.09]
                crs: http://www.opengis.net/def/crs/OGC/1.3/CRS84
        providers:
            - type: feature
              name: PostgreSQL
              data: *pg_conn
              table: dbsm_malta
              id_field: unique_id
              geom_field: geometry
```

> In pygeoapi 0.21.0 `table`, `id_field`, and `geom_field` must be **siblings of `data:`**, not nested inside it.

### Record collection (non-spatial table)

```yaml
    country_stats:
        type: collection
        title: Country statistics
        description: Non-spatial building statistics
        keywords:
            - statistics
        links: []
        extents:
            spatial:
                bbox: [-180, -90, 180, 90]
                crs: http://www.opengis.net/def/crs/OGC/1.3/CRS84
        providers:
            - type: record
              name: PostgreSQL
              data: *pg_conn
              table: country_stats
              id_field: id
```

> Non-spatial tables use `type: record` and omit `geom_field`. An `id_field` is still required.

---

## Running pygeoapi

### PowerShell function (add to `$PROFILE`)

```powershell
function Start-Pygeoapi {
    $env:PYGEOAPI_CONFIG = "$HOME\PythonProjects\pygeoapi-project\my-config.yml"
    $env:PYGEOAPI_OPENAPI = "$HOME\PythonProjects\pygeoapi-project\my-openapi.yml"
    pygeoapi openapi generate $env:PYGEOAPI_CONFIG --output-file $env:PYGEOAPI_OPENAPI
    pygeoapi serve
}
```

```powershell
mamba activate pygeoapi
Start-Pygeoapi
```

> The OpenAPI document must be regenerated every time `my-config.yml` changes.

---

## pg_tileserv Setup

### Download (Windows binary)

```powershell
New-Item -ItemType Directory -Force -Path "$HOME\PythonProjects\pg_tileserv"
cd "$HOME\PythonProjects\pg_tileserv"
Invoke-WebRequest -Uri "https://github.com/CrunchyData/pg_tileserv/releases/download/v1.0.11/pg_tileserv_windows_amd64.zip" -OutFile "pg_tileserv.zip"
Expand-Archive -Path "pg_tileserv.zip" -DestinationPath "."
```

> Download the **release binary** from the Releases page, not the source code repository.

### CORS configuration

Create `config\pg_tileserv.toml` in the pg_tileserv folder:

```toml
[Server]
CORSOrigins = ["*"]
```

### Run

```powershell
$env:DATABASE_URL = "postgresql://postgres:password@localhost:5432/dbsm"
.\pg_tileserv.exe
```

pg_tileserv auto-discovers all spatial tables and exposes them at:
- Landing page: `http://localhost:7800`
- Layer detail: `http://localhost:7800/public.dbsm_malta.json`
- Tiles: `http://localhost:7800/public.dbsm_malta/{z}/{x}/{y}.pbf`

---

## Key Technical Notes

### EPSG:3035 and vector tiles

Tables stored in EPSG:3035 (ETRS89-LAEA) are automatically reprojected to WGS84 by pg_tileserv at tile-serve time. Verify with the layer detail endpoint — `bounds` and `center` should appear in lon/lat degrees.

### source-layer name in MapLibre

pg_tileserv uses the **full `schema.table`** string as the `source-layer` name inside `.pbf` tiles — not just the table name. In MapLibre:

```javascript
map.addLayer({
    'source-layer': 'public.dbsm_malta',  // full schema.table, not just 'dbsm_malta'
    ...
});
```

### Client-side filtering

CQL server-side filtering via pygeoapi 0.21.0 has serialization issues with WKB geometries. Client-side MapLibre expression filtering is more reliable for interactive use:

```javascript
// Numeric filter
map.setFilter('lyr-public_dbsm_malta', ['>', ['get', 'height'], 10]);

// String equality
map.setFilter('lyr-public_dbsm_malta', ['==', ['get', 'source'], 'eubucco']);

// Clear filter
map.setFilter('lyr-public_dbsm_malta', null);
```

---

## Viewer

Serve the viewer HTML from the project folder:

```powershell
cd "$HOME\PythonProjects\pygeoapi-project"
python -m http.server 8080
```

Open `http://localhost:8080/viewer.html`.

> Do not open the HTML file directly via `file://` — the browser will block cross-origin requests to localhost services.

The viewer auto-discovers layers from `pg_tileserv/index.json`, shows service health indicators, supports layer toggle, feature inspection on click, and client-side attribute filtering.

---

## Starting the Full Stack

```powershell
# Terminal 1 — pg_tileserv
cd "$HOME\PythonProjects\pg_tileserv"
$env:DATABASE_URL = "postgresql://postgres:password@localhost:5432/dbsm"
.\pg_tileserv.exe

# Terminal 2 — pygeoapi
mamba activate pygeoapi
Start-Pygeoapi

# Terminal 3 — viewer
cd "$HOME\PythonProjects\pygeoapi-project"
python -m http.server 8080
```

---

## Endpoints Reference

| URL | Description |
|---|---|
| `http://localhost:5000` | pygeoapi landing page |
| `http://localhost:5000/collections` | List all collections |
| `http://localhost:5000/collections/{id}/items` | Feature items (GeoJSON) |
| `http://localhost:5000/openapi` | Swagger UI |
| `http://localhost:7800` | pg_tileserv landing page |
| `http://localhost:7800/index.json` | All available layers |
| `http://localhost:7800/{schema}.{table}.json` | Layer detail and bounds |
| `http://localhost:7800/{schema}.{table}/{z}/{x}/{y}.pbf` | Vector tile |
| `http://localhost:8080/viewer.html` | Map viewer |
