# moon-blazor-showcase

A **self-initiated Blazor WebAssembly (.NET 8) front-end proof** — a small,
hand-built showcase of how I approach a .NET front-end: a design-token layer, a
library of accessible, scoped-CSS components built to a written contract, a
concept page rebuild, and a REST-backed data page with real loading/error/empty
states. It exists to *demonstrate hands-on capability*, not to ship a product.

**Live demo:** <https://touch-moon.github.io/moon-blazor-showcase>

> **Honesty note.** This is personal, self-initiated practice — hands-on .NET
> front-end work I wrote to learn and to evidence specific skills. It is **not**
> production software and not from a commercial engagement. Read every claim
> below as "demonstrated here in this repo," never as "proven in production."

---

## What it is

- **Blazor WebAssembly, .NET 8**, published as a static site to GitHub Pages.
- A **design-token system** (`wwwroot/css/tokens.scss`) compiled to CSS custom
  properties — the single source for color, spacing, type, radius, shadow, and
  motion.
- A **component library** — Button, Input, Badge, Card, DataGrid, Modal — each
  built to [`COMPONENT-CONTRACT.md`](./COMPONENT-CONTRACT.md): typed
  `[Parameter]`s, enum variants, Blazor scoped CSS, BEM class names, tokens
  only, and per-component accessibility requirements.
- Three routed pages: a **component Gallery** (`/`), an **Earth Strong** concept
  rebuild (`/earth-strong`, labelled as a concept, not a client deliverable),
  and a **Data** page (`/data`) that consumes a public REST API.
- An **accessibility baseline** every component and page is held to —
  see [`ACCESSIBILITY.md`](./ACCESSIBILITY.md).

---

## Generic .NET front-end JD requirement → evidence in this repo

A typical .NET / Blazor front-end job description asks for the skills below.
This table maps each to concrete, inspectable evidence here. "Evidence" means
the code exists and runs; it does not imply production scale or tenure.

| JD requirement | Evidence in this repo | Where |
|---|---|---|
| Blazor (WebAssembly or Server) | Blazor WASM SPA bootstrapped and routed | `Program.cs`, `App.razor` |
| C# / .NET 8 | Components, services, and records in C# on `net8.0` | `*.razor`, `moon-blazor-showcase.csproj` |
| Reusable, component-based UI | Six components built to a written contract | `Shared/Components/*`, `COMPONENT-CONTRACT.md` |
| Razor components & data binding | `@bind-Value` / `Value`+`ValueChanged`, `EventCallback` | Input, Modal (per contract) |
| Component lifecycle & state | `OnInitialized`, `IDisposable`, `StateHasChanged` | `Layout/NavMenu.razor` |
| HTML / CSS layout & styling | Scoped CSS with BEM, responsive layout | `*.razor.css`, `Layout/MainLayout.razor.css` |
| SCSS / Sass tooling | `AspNetCore.SassCompiler` compiles tokens on build | `sasscompiler.json`, `wwwroot/css/tokens.scss` |
| Design systems / theming | Token layer as CSS custom properties on `:root` | `wwwroot/css/tokens.scss` |
| SPA routing & navigation | Router + semantic `<nav>` with `aria-current` | `App.razor`, `Layout/NavMenu.razor` |
| REST API consumption (HttpClient) | Typed `HttpClient` GET against a public REST API | `Services/ApiClient.cs`, `Pages/Data.razor` |
| Async/await & resilient UI | Explicit loading / error / empty / retry states | `Pages/Data.razor` |
| Accessibility (WCAG) | Semantic HTML, ARIA, focus management, skip link | `ACCESSIBILITY.md`, `Layout/MainLayout.razor` |
| Responsive design | Mobile-first breakpoints across layout and pages | `Layout/*.razor.css`, `Pages/*` |
| CI/CD & deployment | GitHub Actions build → publish → Pages deploy | `.github/workflows/deploy.yml` |
| Git / source control | This repository's history | `git log` |

Skills **not** evidenced here (stated plainly so the table isn't misread): no
automated test suite, no authentication/authorization, no server-side .NET or
database, and no production traffic. Those are out of scope for a static
front-end proof.

---

## Architecture notes

### WebAssembly vs. Server — and why WASM here
Blazor ships in two hosting models. **Blazor Server** keeps the component tree
on a server and streams UI diffs over a SignalR circuit, so it needs an always-on
.NET host. **Blazor WebAssembly** compiles to a fully client-side SPA that runs
in the browser on the .NET WASM runtime and can be served as plain static files.

This project chose **WebAssembly** deliberately: the goal is a self-hostable,
zero-backend demo that deploys to **GitHub Pages** (static hosting only). WASM
gives that for free, plus offline-capable client routing. The trade-offs I'm
accepting: a larger initial download (the runtime + assemblies) and no
server-side secrets or per-request server logic — neither matters for a public
showcase. If this needed server-enforced auth, DB access, or instant first
paint, Blazor Server (or interactive auto) would be the better call.

### Token system
`wwwroot/css/tokens.scss` is the **single design-token layer**. On every build
and publish, `AspNetCore.SassCompiler` (configured by `sasscompiler.json`,
required over `appsettings.json` for WASM) compiles it to `tokens.css` —
emitting CSS custom properties on `:root` for color (semantic roles + feedback +
primitives), a 4px spacing scale, typography, radius, shadow, motion, z-index,
and layout. The generated `tokens.css` is git-ignored because it is reproducible
from source. Components reference **tokens only** — a literal hex, `px` font
size, or magic-number margin is a contract violation — so the whole UI is
re-themeable from one file.

### Scoped CSS
Styling uses **Blazor CSS isolation**: each component owns a `<Name>.razor.css`
whose rules are automatically scoped to that component and bundled into
`moon-blazor-showcase.styles.css` (the bundle name follows the assembly name).
There are no global component stylesheets and no inline themeable styles. Class
names follow **BEM** (`.block`, `.block__element`, `.block--modifier`), and
styles consume the design tokens rather than hard-coded values. Result: no
cross-component bleed and a predictable, auditable styling surface.

### REST data flow
`Program.cs` registers an `HttpClient` whose `BaseAddress` is the app's
`<base href>`, so relative requests resolve correctly under both local `/` and
the production `/moon-blazor-showcase/` subpath. `Services/ApiClient.cs` performs
a typed `GET` against a public mock REST endpoint
(`https://jsonplaceholder.typicode.com/users`) and maps the JSON to C# records.
`Pages/Data.razor` renders the result through the `DataGrid` component with
**explicit loading, error (with retry), and empty** states and `aria-live`
status messaging — the resilience details a real front-end has to handle, not
just the happy path.

### Deployment
`.github/workflows/deploy.yml` runs on push to `main`: it restores, publishes in
Release, rewrites `<base href>` from `/` to `/moon-blazor-showcase/` in both
`index.html` and the SPA `404.html` fallback, asserts `.nojekyll` (so Pages
doesn't strip Blazor's `_framework/`), uploads the Pages artifact, and deploys.

---

## Project layout

```
moon-blazor-showcase/
├─ Program.cs                     # WASM host + HttpClient(base address)
├─ App.razor                      # Router, default layout, focus-on-navigate
├─ _Imports.razor                 # Shared usings
├─ Layout/                        # MainLayout + accessible NavMenu (+ scoped CSS)
├─ Shared/Components/             # Button, Input, Badge, Card, DataGrid, Modal
├─ Pages/                         # Gallery (/), EarthStrong, Data
├─ Services/                      # ApiClient (REST)
├─ wwwroot/
│  ├─ index.html / 404.html       # app shell + SPA fallback (<base href> rewritten on deploy)
│  └─ css/tokens.scss             # the design-token source
├─ COMPONENT-CONTRACT.md          # normative spec for every component
├─ ACCESSIBILITY.md               # the WCAG checklist every page/component must pass
└─ .github/workflows/deploy.yml   # build → publish → GitHub Pages
```

---

## Run locally

```bash
dotnet restore
dotnet run
# then open the printed http://localhost:<port>
```

`dotnet run` serves at `/`, so `<base href="/" />` is correct locally; the deploy
workflow rewrites it for the Pages subpath. No Node toolchain is required — SCSS
is compiled by the .NET SassCompiler package on build.

---

## Screenshots

> _Placeholder — add captured screenshots here._

| Gallery (`/`) | Earth Strong concept (`/earth-strong`) | Data (`/data`) |
|---|---|---|
| _`docs/screenshots/gallery.png`_ | _`docs/screenshots/earth-strong.png`_ | _`docs/screenshots/data.png`_ |

---

## Scope & honesty (read this last)

This repository is **hands-on, self-initiated** front-end work. It demonstrates
that I can architect tokens, build accessible Blazor components to a written
contract, consume a REST API with proper UI states, and ship a static .NET app
through CI. It is **not** a production system and makes **no claim of proven
production .NET experience**. The Earth Strong page is a **concept rebuild** of
my own design, not a client deliverable.
