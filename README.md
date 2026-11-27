# Ridge to Coast

An interactive ecological map of the **eastern US watershed corridor**. It runs from the Appalachian ridge, across the Piedmont and the Atlantic Seaboard Fall Line, down to the Tidewater and the coast. It is built to help residents understand their land and act on it: when to plant, frost risk, which native plants suit their area, and current streamflow.

**22 states · 10 ecological regions · 76 corridor cities · USDA hardiness zones 3b–10a**, plus live frost, observation and streamflow data.

Live at **[ridgetocoast.com](https://ridgetocoast.com)** · API at **`api.ridgetocoast.com`** ([OpenAPI spec](api/openapi.yaml))

---

## Quick start

No `npm install` and no build step. The frontend is plain static files and the tests use Node built-ins.

```bash
git clone https://github.com/ridgetocoast/ridge-to-coast.git
cd ridge-to-coast

# Serve the app (it must be served from app/; the site root is app/)
python3 -m http.server 8000 --directory app
# → http://localhost:8000
```

Locally the frontend calls the **preprod** API (`preprod.ridgetocoast.com`). `API_BASE` in [app/map.js](app/map.js) picks the API host from the page hostname, so no config is needed.

Requirements: Node.js 20 or 22 (CI runs both) and, for the E2E suite only, Python 3.12 with [uv](https://docs.astral.sh/uv/).

---

## What it shows

| Layer / Feature | Description |
|---|---|
| **Fall Line** | Approximate path of the geological boundary from Peekskill NY / Hudson Highlands (41.3°N) south through Paterson NJ, Trenton NJ, Baltimore MD, DC, Fredericksburg, Richmond, Raleigh, Columbia SC, Augusta GA, Macon GA to Columbus GA (32.5°N). Click for an ecotone popup with native plants and transitional soil profile. |
| **New England Fall Zone** | Separate fall zone from Augusta ME south through Manchester NH, Lowell MA, Pawtucket RI to Waterbury CT — the mill-city fall line that powered the Industrial Revolution. |
| **Coastal Plain (Tidewater)** | East of the mid-Atlantic fall line — flat terrain, sandy/silty sedimentary soils, tidal rivers. Eastern boundary follows the actual US Atlantic coastline (Natural Earth 50m data), including the Outer Banks and Georgia Sea Islands. Click for native plant recommendations and soil profile. |
| **New England Coastal Lowland** | Glacial outwash and marine sediments SE of the New England fall zone — coastal CT, RI, MA, Long Island, and Cape Cod. Same coastal ecology as the mid-Atlantic Tidewater. |
| **Piedmont** | West of the fall line — rolling hills, ancient crystalline bedrock, heavy clay soils. Extends from Maryland through the Virginia and Carolina Piedmont to NW Georgia. |
| **New England Upland** | Glacially scoured crystalline upland NW of the New England fall zone — the equivalent of the Piedmont in CT, MA, NH, VT, and ME. |
| **Blue Ridge / Appalachian Mountains** | Ancient crystalline highlands from South Mountain PA south through the Shenandoah, Black Mountains NC, and Great Smoky Mountains to NW Georgia. Elevations 1,500–6,600 ft, strongly acidic soils, spruce-fir forests and Southern Appalachian endemics. |
| **Valley and Ridge / Great Appalachian Valley** | Parallel limestone ridges and fertile valley floors west of the Blue Ridge — the Shenandoah Valley (VA/WV), Cumberland Valley (MD/PA), Tennessee Valley, and Coosa Valley (AL/GA). Rich Alfisols support world-class orchards and grain farms. |
| **Gulf Coastal Plain** | Southern continuation of the Atlantic Coastal Plain wrapping around the base of the Appalachians — AL/MS fall line, Memphis Embayment, Florida panhandle, and northern Florida peninsula. Tertiary sands and limestone, longleaf pine savannas, cypress swamps. |
| **Great Lakes Basin** | Wisconsin, Michigan, northern Illinois/Indiana/Ohio, and western New York — the glacially sculpted basin holding 21% of Earth's surface fresh water. Calcareous Alfisols from limestone drift, lake-effect snowbelts, and the oak savanna–boreal forest transition. |
| **Interior Lowlands / Ohio Valley** | Central/western Ohio, Indiana, Illinois, Kentucky, and central Tennessee — the Ohio–Tennessee–Cumberland river drainages west of the Appalachian Plateau. Some of the deepest, most fertile Alfisols and Mollisols in North America underlie the Bluegrass horse country, Nashville Basin, and Midwest corn belt. |
| **Major Rivers** | Invisible interactive layer — click any river for a detail page with drainage basin, fall line crossing, and ecological notes. Covers the James, Roanoke, Rappahannock, Potomac, Susquehanna, Delaware, Hudson, Connecticut, Savannah, Altamaha, Chattahoochee, and more. |
| **Community gardens** | Optional legend toggle — community and public gardens from OpenStreetMap, served by the `/v1/gardens` Workers endpoint (Overpass proxy, 24 h edge cache). Click for a detail page. |
| **Seasonal Intelligence Card** | Live growing season data for any location: NWS frost risk, planting window from USDA hardiness zone calendar, recent iNaturalist plant observations, and nearest USGS river gauge flow. |
| **Detail pages** | Hash-routed pages (`#detail/region/piedmont`, `#detail/zone/7b`, `#detail/river/james`) with full ecological writeups, native plant lists, soil profiles, and city tables. Shareable URLs. |
| **Hardiness Zones** | USDA Plant Hardiness Zones 3b–10a across 22 states, lazy-loaded and cached. Semi-transparent overlay so region shading remains visible beneath. Zone-code labels (e.g. `7b`) appear on each polygon at zoom ≥ 9. |
| **City markers** | 76 corridor cities — fall line, Appalachian, Great Lakes, and Ohio Valley — shown as white circles with a pink border. Click for a popup with: river crossed, founding context (head of navigation history), soil type, and hardiness zone. Hover shows city name tooltip. Toggle in the legend. |
| **Location search** | Bottom search bar — enter a zip code or city name to fly the map to that location. GPS "locate me" button also supported. Results outside the corridor get a contextual note. |

---

## Architecture

| Layer | Technology | Path |
|---|---|---|
| Frontend | [Leaflet](https://leafletjs.com) 1.9.4, vendored (no npm, no CDN), plain ES5 + service worker | [app/](app/) |
| Geo helpers | Pure JS, no DOM or Leaflet dependency; shared with the Workers | [app/lib/geo-data.js](app/lib/geo-data.js), [app/lib/geo-data-core.js](app/lib/geo-data-core.js) |
| Data | GeoJSON: EPA Level III ecoregions, USDA hardiness zones, watersheds | [app/data/](app/data/) |
| API | Cloudflare Workers: `/v1/ecoregion`, `/v1/calendar`, `/v1/plants`, `/v1/gardens` | [workers/](workers/), [api/openapi.yaml](api/openapi.yaml) |
| Hosting | Cloudflare Pages (frontend) + Workers (API) | [wrangler.toml](wrangler.toml) |
| Infra | Terraform: Cloudflare Pages/DNS/Workers/R2/WAF, GitHub environments and secrets | [infra/terraform/](infra/terraform/) |
| Base tiles | [CARTO](https://carto.com) `dark_all` (keyless) | — |
| Geocoding | [Nominatim](https://nominatim.openstreetmap.org) (keyless) | — |
| Live data | NWS `api.weather.gov` · iNaturalist API v1 · USGS Water Services · OSM Overpass | — |

**Frontend ↔ API status:** the gardens layer calls the Workers API. The ecoregion, calendar and plant data in the UI still come from bundled data in `geo-data.js`, and switching them to the API is the remaining MVP item.

---

## Repository layout

```
ridge-to-coast/
├── app/                          # Frontend, deployed as-is to Cloudflare Pages
│   ├── index.html                # App shell, CSP <meta>, legend, search bar
│   ├── map.js                    # Leaflet init, layers, routing, live-data hydration, API_BASE
│   ├── style.css                 # Mobile-first dark theme
│   ├── sw.js                     # Service worker (precache + offline fallback)
│   ├── manifest.json             # PWA manifest
│   ├── lib/                      # geo-data(.js|-core.js) + vendored Leaflet
│   ├── data/                     # regions / hardiness / watersheds GeoJSON, planting-calendar.js
│   ├── scripts/                  # Data-pipeline CLIs (EPA, hardiness, coastline, watersheds)
│   ├── docs/environments.md      # Environment and deploy reference
│   └── tests/
│       ├── geo.test.js           # Geo helper unit tests
│       ├── pipeline.test.js      # Data-pipeline script tests
│       ├── sw.test.js            # Service-worker precache tests
│       └── e2e/                  # Python Playwright + pytest
├── workers/                      # Cloudflare Workers API
│   ├── index.js                  # Router + CORS
│   ├── ecoregion.js · calendar.js · plants.js · gardens.js
│   └── tests/                    # node:test handler tests
├── api/openapi.yaml              # OpenAPI 3.1 spec
├── infra/terraform/              # Cloudflare + GitHub IaC (see its README)
├── scripts/
│   ├── smoke-api.sh              # Post-deploy smoke test for an API host
│   └── audit-cloudflare-config.mjs  # Read-only Cloudflare config audit
├── .github/workflows/            # CI/CD (8 workflows, see below)
└── wrangler.toml                 # Workers config (production / preview / alpha envs)
```

---

## Testing

```bash
# App unit tests: geo helpers, data pipeline, service worker (379 tests)
node --test app/tests/*.test.js

# Workers API unit tests (29 tests)
node --test workers/tests/*.test.js
```

Use the glob form. Passing a bare directory fails on Node 22+.

### E2E (Python Playwright)

One-time setup:

```bash
uv venv .venv --python 3.12
uv pip install --python .venv/bin/python -r app/tests/e2e/requirements.txt
.venv/bin/playwright install chromium
```

Run:

```bash
python3 -m http.server 8000 --directory app &
.venv/bin/python -m pytest app/tests/e2e/ --base-url http://localhost:8000 -v
```

Both `--directory app` and `--base-url` are required. Without them every page load 404s.

### Smoke-test a deployed API

```bash
./scripts/smoke-api.sh https://api.ridgetocoast.com
```

---

## Environments and deployment

| Env | Frontend | API | Trigger |
|---|---|---|---|
| Production | `ridgetocoast.com` | `api.ridgetocoast.com` | Push to `main` → staged → manual promote |
| Preprod | `*.ridgetocoast.pages.dev` | `preprod.ridgetocoast.com` | Pull request against `main` |
| Alpha | manual | `alpha.ridgetocoast.com` | `workflow_dispatch` |

**Production API release (blue-green):**

1. A push to `main` runs **Deploy API**, which calls `wrangler versions upload --env production`. The new version is staged but not live.
2. Verify the change on `preprod.ridgetocoast.com`.
3. Go to **Actions → Promote / Rollback Workers API → `promote` + `production`**. This makes the version live and runs the smoke checks.
4. To roll back, run the same workflow with `rollback` + `production`.

Every deploy job `needs:` the full test suite, and every live deploy is followed by `scripts/smoke-api.sh`.

| Workflow | Purpose |
|---|---|
| `test.yml` | Unit (Node 20 + 22) and E2E suites. Reusable (`workflow_call`) and used to gate the deploy workflows |
| `deploy-pages.yml` | Frontend → Cloudflare Pages |
| `deploy-workers.yml` | Stage production API; deploy alpha |
| `deploy-workers-preview.yml` | PR preview API (`pull_request_target`, limited to OWNER/MEMBER/COLLABORATOR) |
| `promote-workers.yml` | Manual promote/rollback |
| `infra.yml` | Terraform plan (weekly drift gate) and apply |
| `audit-config.yml` | Weekly read-only Cloudflare config audit |
| `update-epa-regions.yml` | Manual EPA ecoregion refresh |

See [app/docs/environments.md](app/docs/environments.md) for the environment and deploy reference. Each GitHub Environment exposes one `CLOUDFLARE_API_TOKEN` secret, and Terraform issues and rotates those tokens. See [infra/terraform/README.md](infra/terraform/README.md) for the token model and the first-apply runbook.

---

## Data pipelines

### Region data (EPA Level III ecoregions)

`app/data/regions.geojson` is built from EPA Level III ecoregion boundaries. EPA revises these boundaries about once a decade, so the refresh is **manual**: go to **Actions → "Update EPA Ecoregions" → Run workflow**. To run it locally:

```bash
node app/scripts/fetch-epa-ecoregions.js
node app/scripts/extract-regions.js /tmp/us_eco_l3.geojson app/data/regions.geojson
node --test app/tests/*.test.js
```

ArcGIS endpoint: `geodata.epa.gov/arcgis/rest/services/ORD/USEPA_Ecoregions_Level_III_and_IV/MapServer/2`

### Hardiness zones

The raw ophz GeoJSON files (~0.1–1.6 MB per state) are not committed. Run the processing script to regenerate `app/data/hardiness.geojson`:

```bash
BASE=https://raw.githubusercontent.com/kgjenkins/ophz/refs/heads/master/geojson

for STATE in ME NH VT MA RI CT NY NJ DE MD PA WV VA NC SC GA FL AL MS TN KY OH; do
  curl -sL "$BASE/ophz_${STATE}.geojson" -o /tmp/ophz_${STATE}.geojson
done

node -e "
  const fs = require('fs');
  const states = ['ME','NH','VT','MA','RI','CT','NY','NJ','DE','MD','PA','WV','VA','NC','SC','GA','FL','AL','MS','TN','KY','OH'];
  const features = states.flatMap(s =>
    JSON.parse(fs.readFileSync('/tmp/ophz_' + s + '.geojson')).features);
  fs.writeFileSync('/tmp/ophz_merged.geojson',
    JSON.stringify({ type:'FeatureCollection', features }));
  console.log('Total features:', features.length);
"

node app/scripts/process-hardiness.js /tmp/ophz_merged.geojson app/data/hardiness.geojson
```

Result: 5125 features, zones 3b–10a, covering the full eastern corridor from Maine to Florida.

**Known data gaps:** Washington DC is not a US state so is excluded from state-level ophz files. DC zone polygons from Maryland border to DC proper may have gaps near Rock Creek Park and the Potomac waterfront.

---

## Security

- **Content Security Policy.** A `<meta>` CSP in `app/index.html` restricts scripts to `'self'`, tiles to CARTO, and live-data requests to the NWS, iNaturalist, USGS and API hosts. It blocks `eval` and inline scripts.
- **No third-party code at runtime.** Leaflet is vendored in `app/lib/` and all assets are served from the same origin.
- **No API keys.** Every upstream data source is free and keyless.
- **Hardened release path.** Deploys are gated on tests and followed by smoke checks. CI tokens are scoped per environment, PR previews are limited to trusted authors, and a weekly config audit runs.
- **Free-plan edge security (pending Terraform apply):** [infra/terraform/waf.tf](infra/terraform/waf.tf) defines Free-plan edge rules — pinning Bot Fight Mode off (`fight_mode = false`), adding a Free API rate-limiting rule (30 req/10s) and two method/scanner guard rules, while preserving Cloudflare's Free CVE Managed Ruleset.

---

## Data accuracy

The fall line path is **approximate**, derived from published USGS geological maps. Key verifiable river crossings used as anchors:

| City / Location | River | Coordinates |
|---|---|---|
| Peekskill NY | Hudson (Highlands boundary) | 41.290°N, 73.920°W |
| Paterson NJ | Passaic (Great Falls) | 40.917°N, 74.174°W |
| Trenton NJ | Delaware | 40.220°N, 74.770°W |
| Philadelphia PA | Schuylkill / Delaware | 40.000°N, 75.100°W |
| Great Falls, MD/VA | Potomac | 39.000°N, 77.245°W |
| Richmond, VA | James (Belle Isle) | 37.527°N, 77.464°W |
| Raleigh, NC | Neuse (Falls of Neuse) | 35.897°N, 78.648°W |
| Columbia, SC | Congaree / Saluda | 34.000°N, 81.030°W |
| Augusta, GA | Savannah | 33.470°N, 82.020°W |
| Columbus, GA | Chattahoochee | 32.460°N, 84.990°W |

---

## Contributing

- **Zero npm.** Don't add `package.json` or `node_modules`; use Node built-ins only.
- **Tests first.** Add a unit test for a new geo helper in `app/tests/geo.test.js` before wiring the helper into `map.js`.
- `haversineKm([lon, lat], [lon, lat])` takes **longitude first** (GeoJSON order).
- Use `API_BASE` for every Workers API call. Never hardcode `api.ridgetocoast.com`.
- Write one logical change per commit, with an imperative commit message.
- Issues and PRs live on [`ridgetocoast/ridge-to-coast`](https://github.com/ridgetocoast/ridge-to-coast/issues).

---

## Roadmap

- [x] Ecological map: 10 regions, 76 cities, fall line, rivers, hardiness zones, detail pages
- [x] Seasonal Intelligence Card: NWS frost, iNaturalist, USGS streamflow
- [x] Cloudflare Pages + `ridgetocoast.com`; preprod/alpha environments; blue-green API deploys
- [x] Workers API: `/v1/ecoregion`, `/v1/calendar`, `/v1/plants`, `/v1/gardens`
- [x] Release gates: test-gated deploys, post-deploy smoke checks, config audit
- [ ] Wire the frontend's ecoregion/calendar/plants to the Workers API (gardens is done)
- [ ] Apply Free-plan edge security ([infra/terraform/waf.tf](infra/terraform/waf.tf)) and set the Terraform `infra` secrets
- [ ] Mobile PWA polish, watershed education module, custom org layers

---

## License

GPL-2.0. See [app/LICENSE](app/LICENSE).
