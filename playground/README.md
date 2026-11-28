# vsql-mbt playground

Browser playground: paste annotated SQL, get Spark / PostgreSQL output side by
side plus deps / graph / plan / lint. Zero build dependencies — a static page
plus the `playground.js` bundle that `moon build --target js` produces.

## Build

```sh
./build.sh
```

(= `moon build --target js` + copy the bundle into `playground/` — no npm,
no bundler, no other dependencies.)

## Run

Open `index.html` directly in a browser (double-click), or serve the directory:

```sh
python -m http.server 8000   # then http://localhost:8000
```

No npm install, no bundler, no framework. The page calls the six functions
mounted on `globalThis` by `playground.js` (`vsqlEmit` / `vsqlPlan` /
`vsqlDeps` / `vsqlGraph` / `vsqlLint` / `vsqlVersion`).
