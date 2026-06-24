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
