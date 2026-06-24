#!/usr/bin/env bash
#
# moon-blazor-showcase — multi-agent build orchestration for the Claude Code CLI
# ---------------------------------------------------------------------------
# Phase 0 (Opus, sequential)  -> scaffold + tokens + COMPONENT-CONTRACT.md
# Phase 1 (5 agents, PARALLEL) -> components + pages + deploy/readme
# Phase 2 (Opus, sequential)  -> integrate + build + a11y QA + deploy
#
# Prereqs:
#   - .NET 8 SDK installed         (dotnet --version)
#   - Claude Code CLI installed    (claude --version)
#   - Run this from INSIDE the repo:
#       mkdir moon-blazor-showcase && cd moon-blazor-showcase && git init
#       cp /path/to/run-blazor-build.sh . && ./run-blazor-build.sh
#
# Models: aliases opus / sonnet. To pin Opus 4.8 exactly set OPUS=claude-opus-4-8.
set -euo pipefail

OPUS="${OPUS:-opus}"
SONNET="${SONNET:-sonnet}"
PERM="${PERM:---permission-mode acceptEdits}"   # or: --dangerously-skip-permissions
PDIR="./_agent-prompts"
LDIR="./_agent-logs"
mkdir -p "$PDIR" "$LDIR"

# --- write prompt files once (edit them after first run if you want) ----------
write() { [ -f "$PDIR/$1" ] || cat > "$PDIR/$1"; }

write p0.md <<'EOF'
You are scaffolding a Blazor WebAssembly (.NET 8) portfolio project named
moon-blazor-showcase. Self-initiated front-end proof; be honest, never overstate.

Tasks:
1. Create a Blazor WebAssembly .NET 8 project. Configure it for static hosting on
   GitHub Pages (handle <base href> for the /moon-blazor-showcase/ subpath; publish
   outputs wwwroot).
2. Add SCSS via AspNetCore.SassCompiler. Author wwwroot/css/tokens.scss as the single
   design-token layer: color, spacing (4px scale), typography, radius, shadow tokens
   as CSS custom properties on :root, plus a small reset and base typography.
3. Build Layout/MainLayout.razor and Layout/NavMenu.razor with accessible routes:
   Gallery (/), Earth Strong (/earth-strong), Data (/data). Semantic <nav>,
   aria-current, keyboard focusable.
4. Write COMPONENT-CONTRACT.md, the precise spec every component author must follow.
   For Button, Input, Badge, Card, DataGrid, Modal define: file location
   (Shared/Components/<Name>/<Name>.razor + .razor.css), [Parameter] list with types,
   variants/states (e.g. Button: variant primary|secondary|ghost, size sm|md, disabled,
   loading), CSS class naming, which tokens to use, and accessibility requirements
   (roles, aria-*, keyboard). Components use scoped CSS (.razor.css) and tokens only,
   no hard-coded colors.
5. dotnet build must pass. Commit: "foundation: scaffold, tokens, layout, contract".

Only touch: *.csproj, Program.cs, wwwroot/css/tokens.scss, Layout/*, App.razor,
COMPONENT-CONTRACT.md. Do NOT create the components or pages. Print the full
COMPONENT-CONTRACT.md at the end.
EOF

write p1a.md <<'EOF'
Implement three Blazor (.NET 8) components per COMPONENT-CONTRACT.md exactly: Button,
Input, Badge. For each create Shared/Components/<Name>/<Name>.razor and <Name>.razor.css.
Use [Parameter]s, variants, and states from the contract. Scoped CSS only, design tokens
only (no hard-coded colors). Meet the contract accessibility requirements (aria-*,
keyboard, focus-visible). Brief XML doc comments. Do NOT modify any file outside
Shared/Components/Button|Input|Badge. Do NOT touch Gallery, NavMenu, or shared files.
Assume the foundation already builds. Production-clean, no TODOs.
EOF

write p1b.md <<'EOF'
Implement three Blazor (.NET 8) components per COMPONENT-CONTRACT.md exactly: Card,
DataGrid, Modal. Create Shared/Components/<Name>/<Name>.razor and <Name>.razor.css each.
DataGrid takes a generic IEnumerable plus column definitions and renders an accessible
<table> (scope, caption, keyboard). Modal uses role="dialog", aria-modal, focus trap,
Esc to close. Scoped CSS + tokens only. Only touch Shared/Components/Card|DataGrid|Modal.
Do not modify shared files, Gallery, or NavMenu. No TODOs.
EOF

write p1c.md <<'EOF'
Reimplement one or two sections of the Earth Strong Canada design (hero + feature/product
card grid) as Pages/EarthStrong.razor (+ .razor.css), pixel-perfect and responsive, using
the components and tokens from COMPONENT-CONTRACT.md. This is a CONCEPT REBUILD of my own
design; label it as such in a short comment and do not present it as a client deliverable.
Reference: Earth Strong is B2B agricultural nutrition, clean editorial layout, strong type
hierarchy. Put images under wwwroot/assets/earthstrong/. Meet WCAG: semantic landmarks,
alt text, contrast, heading order. Only touch Pages/EarthStrong.razor, its .razor.css, and
wwwroot/assets/earthstrong/*. The route already exists in NavMenu; do not edit shared files.
EOF

write p1d.md <<'EOF'
Build Pages/Data.razor (+ .razor.css) and Services/ApiClient.cs for a Blazor WebAssembly
(.NET 8) app. ApiClient uses HttpClient to GET a public mock REST endpoint
(https://jsonplaceholder.typicode.com/users) and maps it to a typed C# record. Data.razor
renders the result in the DataGrid component (per contract) with explicit loading, error,
and empty states. Handle exceptions, show a retry. Accessible status messaging (aria-live).
Only touch Pages/Data.razor, its .razor.css, and Services/ApiClient.cs. Do not edit shared
files, Gallery, or NavMenu.
EOF

write p1-deploy.md <<'EOF'
For the moon-blazor-showcase Blazor WebAssembly (.NET 8) repo:
1. Write .github/workflows/deploy.yml that builds and publishes the Blazor WASM app to
   GitHub Pages on push to main (dotnet publish, fix <base href> for the
   /moon-blazor-showcase/ subpath, upload Pages artifact, deploy). Live URL target:
   https://touch-moon.github.io/moon-blazor-showcase
2. Write README.md: what the project is (self-initiated Blazor/.NET front-end proof), a
   "Generic .NET front-end JD requirement -> evidence in this repo" mapping table,
   architecture notes (WASM vs Server choice, token system, scoped CSS, REST), live URL,
   screenshots placeholder. Honesty guard: hands-on / self-initiated, never "proven
   production .NET".
3. Write ACCESSIBILITY.md: the WCAG checklist every component/page must pass.
Only touch .github/workflows/deploy.yml, README.md, ACCESSIBILITY.md.
EOF

write p2.md <<'EOF'
Integrate moon-blazor-showcase after the parallel phase.
1. Build Pages/Gallery.razor: a component gallery showing every component (Button, Input,
   Badge, Card, DataGrid, Modal) with all variants/states, per COMPONENT-CONTRACT.md.
2. Ensure NavMenu routes work and aria-current is correct.
3. Run dotnet build; fix every error/warning from the parallel work; reconcile any contract
   drift between components.
4. Accessibility + responsive QA across Gallery, Earth Strong, Data: keyboard nav,
   focus-visible, contrast, mobile breakpoints. Fix issues.
5. Confirm the GitHub Actions deploy succeeds and the live URL renders; capture screenshots
   into the README placeholder.
6. Final honesty check: no claim of production/proven .NET anywhere; Earth Strong labeled as
   concept rebuild.
Touch Gallery.razor, NavMenu.razor, and targeted fixes only. Report the live URL and a short
"what this proves" summary.
EOF

# --- runner -------------------------------------------------------------------
run() {  # run <model> <name> <promptfile>
  local model="$1" name="$2" file="$3"
  echo "▶ start $name ($model)"
  claude -p "$(cat "$PDIR/$file")" --model "$model" $PERM > "$LDIR/$name.log" 2>&1
  echo "✓ done  $name  (log: $LDIR/$name.log)"
}

echo "=== Phase 0: foundation (Opus, sequential) ==="
run "$OPUS" p0 p0.md

echo "=== Phase 1: components + pages + deploy (PARALLEL) ==="
run "$SONNET" p1a p1a.md &
run "$SONNET" p1b p1b.md &
run "$SONNET" p1c p1c.md &
run "$SONNET" p1d p1d.md &
run "$OPUS"   p1deploy p1-deploy.md &
wait
echo "All Phase 1 agents finished."

echo "=== Phase 2: integrate + build + QA + deploy (Opus, sequential) ==="
run "$OPUS" p2 p2.md

echo "=== DONE. Review _agent-logs/, run 'dotnet build', then push to GitHub. ==="
