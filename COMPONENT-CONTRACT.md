# COMPONENT-CONTRACT.md

The binding specification for every component in **moon-blazor-showcase**. If you
are authoring a component, this file is the source of truth — match it exactly.
Parameter names, types, variant names, CSS class names, and accessibility
behaviours are **normative**: other agents build the Gallery and pages against
these names, so drift breaks integration.

> **Honesty note.** This is a self-initiated front-end proof, not a production
> deliverable. Build it cleanly and accessibly; do not overstate what it is.

---

## 0. Global rules (apply to all components)

### 0.1 File layout

```
Shared/Components/<Name>/
  <Name>.razor        # markup + @code
  <Name>.razor.css    # scoped styles (Blazor CSS isolation)
```

One component per folder. No code-behind `.razor.cs` is required; keep `@code` in
the `.razor` file unless a component genuinely needs a partial class.

### 0.2 Namespace

Every component `.razor` **must** declare:

```razor
@namespace moon_blazor_showcase.Components
```

This flattens all components into one namespace regardless of folder depth, so a
consumer adds a single `@using moon_blazor_showcase.Components` (in a page or in
`_Imports.razor`) to use every component. Do **not** rely on the folder-derived
namespace.

> `_Imports.razor` does **not** pre-import this namespace — that would fail to
> compile until the first component exists. The Gallery/page authors add the
> `@using` themselves.

### 0.3 Styling — scoped CSS + tokens ONLY

- All styles live in the component's `.razor.css` (Blazor scoped CSS). No global
  stylesheets, no inline `style="..."` for anything themeable.
- **No hard-coded colors, spacing, font sizes, radii, shadows, or z-indexes.**
  Use the CSS custom properties from `wwwroot/css/tokens.scss` (catalogued in
  §1). A literal hex color, `px` font size, or magic-number margin is a contract
  violation.
- Layout-only literals (`100%`, `0`, `1px` hairline borders, `auto`,
  `flex: 1`) are allowed. Everything with a design meaning comes from a token.
- Respect `prefers-reduced-motion` — tokens already gate global motion; do not
  re-introduce unconditional animation.

### 0.4 CSS class naming — BEM

```
.block                 /* the component root: .btn, .card, .field … */
.block__element        /* a part: .card__header, .field__input … */
.block--modifier       /* a variant/state: .btn--primary, .badge--solid … */
```

- One root block per component, lowercase, hyphenated.
- Variants and sizes are modifiers (`.btn--primary`, `.btn--sm`), never separate
  blocks.
- Boolean states that map to native attributes (`disabled`) may be styled via the
  attribute selector (`.btn:disabled`) instead of a modifier class.

### 0.5 Parameter conventions

- Public, settable inputs are `[Parameter]` C# properties in PascalCase.
- Closed option sets are **C# enums** (declared in the component's `@code`), not
  loose strings — e.g. `ButtonVariant.Primary`, not `"primary"`.
- Two-way binding uses the `Value` / `ValueChanged` pair (enables `@bind-Value`).
- Every interactive component accepts arbitrary pass-through attributes:

  ```csharp
  [Parameter(CaptureUnmatchedValues = true)]
  public IReadOnlyDictionary<string, object>? AdditionalAttributes { get; set; }
  ```

  Splat these onto the root rendered element (`@attributes="AdditionalAttributes"`)
  so consumers can add `id`, `data-*`, `aria-*`, `title`, etc.
- Provide sensible defaults so a zero-parameter usage renders something valid.
- Add a brief XML doc comment to each public parameter.

### 0.6 Accessibility baseline (every component)

- Render the correct **semantic element** first; reach for ARIA only to fill gaps.
- Visible keyboard focus everywhere via the global `:focus-visible` ring (do not
  remove outlines without a token-based replacement).
- Never convey meaning by color alone (pair with text, icon, or shape).
- All interactive targets reachable and operable by keyboard.
- Text/!background contrast ≥ WCAG AA (4.5:1 normal, 3:1 large). The semantic
  tokens are chosen to comply; keep pairings as specified.

### 0.7 Definition of done (per component)

- [ ] Folder + `.razor` + `.razor.css` as in §0.1, `@namespace` per §0.2.
- [ ] Parameters match this contract's names/types exactly.
- [ ] All enums/variants/sizes/states implemented.
- [ ] Scoped CSS, tokens only, BEM names.
- [ ] Accessibility requirements met (roles, `aria-*`, keyboard).
- [ ] `AdditionalAttributes` splat present (interactive components).
- [ ] XML doc comments on public parameters.
- [ ] No TODOs, no `Console.WriteLine`, no dead code. `dotnet build` clean.

---

## 1. Token reference (what you may use)

All are CSS custom properties on `:root`. Names are stable.

**Color — semantic roles (prefer these):**
`--color-bg`, `--color-surface`, `--color-surface-raised`, `--color-surface-sunken`,
`--color-text`, `--color-text-muted`, `--color-text-subtle`, `--color-text-inverse`,
`--color-border`, `--color-border-strong`,
`--color-primary`, `--color-primary-hover`, `--color-primary-active`, `--color-on-primary`,
`--color-focus-ring`, `--color-overlay`.

**Color — feedback (base + soft tint):**
`--color-success` / `--color-success-soft`, `--color-warning` / `--color-warning-soft`,
`--color-danger` / `--color-danger-soft`, `--color-info` / `--color-info-soft`.

**Color — primitives (use only when a role doesn't fit):**
`--color-brand-50…900`, `--color-neutral-0,50,100,200,300,400,500,600,700,800,900`.

**Spacing — 4px scale:** `--space-0,1,2,3,4,5,6,8,10,12,16,20,24`
(value = step × 4px → `--space-1` = 4px, `--space-4` = 16px, `--space-24` = 96px).

**Typography:** `--font-sans`, `--font-mono`;
`--font-size-xs,sm,md,lg,xl,2xl,3xl,4xl`;
`--font-weight-regular,medium,semibold,bold`;
`--line-height-tight,snug,normal,relaxed`;
`--letter-spacing-tight,normal,wide`.

**Radius:** `--radius-xs,sm,md,lg,xl,pill,full`.

**Shadow:** `--shadow-xs,sm,md,lg`, `--shadow-focus`.

**Motion:** `--transition-fast`, `--transition-base`, `--ease-standard`, `--ease-emphasized`.

**Z-index:** `--z-base,dropdown,sticky,overlay,modal,toast`.

**Layout:** `--layout-max-width`, `--layout-gutter`, `--header-height`.

**Utility class (global, from tokens.scss):** `.visually-hidden` for
screen-reader-only text.

---

## 2. Button

**Location:** `Shared/Components/Button/Button.razor` (+ `.razor.css`)
**Root element:** native `<button>`.

### Parameters

| Name | Type | Default | Description |
|---|---|---|---|
| `Variant` | `ButtonVariant` | `Primary` | Visual emphasis. |
| `Size` | `ButtonSize` | `Md` | Control size. |
| `Type` | `ButtonType` | `Button` | Maps to HTML `type` (`button`/`submit`/`reset`). |
| `Disabled` | `bool` | `false` | Disables interaction; sets `disabled`. |
| `Loading` | `bool` | `false` | Shows spinner, sets `aria-busy="true"`, blocks interaction. |
| `IconStart` | `RenderFragment?` | `null` | Optional leading icon slot. |
| `IconEnd` | `RenderFragment?` | `null` | Optional trailing icon slot. |
| `OnClick` | `EventCallback<MouseEventArgs>` | — | Click handler. |
| `ChildContent` | `RenderFragment?` | `null` | Button label. |
| `AdditionalAttributes` | `IReadOnlyDictionary<string, object>?` | `null` | Splat onto `<button>`. |

```csharp
public enum ButtonVariant { Primary, Secondary, Ghost }
public enum ButtonSize { Sm, Md }
public enum ButtonType { Button, Submit, Reset }
```

### Variants & states

- **Variants:** `Primary` (solid brand), `Secondary` (surface + border),
  `Ghost` (transparent, text only).
- **Sizes:** `Sm`, `Md`.
- **States:** default, `:hover`, `:active`, `:focus-visible`, `disabled`,
  `loading`. `loading` implies non-interactive (also render as disabled).

### CSS classes

`.btn` · `.btn--primary` · `.btn--secondary` · `.btn--ghost` · `.btn--sm` ·
`.btn--md` · `.btn--loading` · `.btn__icon` · `.btn__label` · `.btn__spinner`.

### Tokens

- Primary: `--color-primary` (bg), `--color-on-primary` (text),
  `--color-primary-hover`, `--color-primary-active`.
- Secondary: `--color-surface` (bg), `--color-border` (border), `--color-text`;
  hover `--color-surface-raised`.
- Ghost: transparent bg, `--color-text`; hover `--color-neutral-100`.
- Shared: `--radius-md`; padding from `--space-*` (Sm ≈ `--space-1`/`--space-3`,
  Md ≈ `--space-2`/`--space-4`); `--font-size-sm`/`--font-weight-medium`;
  `--transition-fast` + `--ease-standard`; focus uses `--shadow-focus` and/or the
  global focus ring.

### Accessibility

- Native `<button>` → Enter/Space activation for free.
- `disabled` → `disabled` attribute. `Loading` → `aria-busy="true"` **and**
  non-interactive; spinner is `aria-hidden="true"`.
- Icon-only usage (no `ChildContent`) **requires** an `aria-label` via
  `AdditionalAttributes`; document this. Decorative icons are `aria-hidden`.
- Focus visible via `:focus-visible`.

---

## 3. Input

**Location:** `Shared/Components/Input/Input.razor` (+ `.razor.css`)
**Root element:** `<div class="field">` wrapping `<label>` + `<input>` + messages.

### Parameters

| Name | Type | Default | Description |
|---|---|---|---|
| `Value` | `string?` | `null` | Bound value (supports `@bind-Value`). |
| `ValueChanged` | `EventCallback<string?>` | — | Change callback for binding. |
| `Label` | `string?` | `null` | Visible `<label>` text (tied to input via `for`/`id`). |
| `Type` | `InputType` | `Text` | Maps to HTML `input type`. |
| `Placeholder` | `string?` | `null` | Placeholder text. |
| `Size` | `InputSize` | `Md` | Control size (matches Button scale). |
| `Disabled` | `bool` | `false` | Disables the input. |
| `Readonly` | `bool` | `false` | Read-only input. |
| `Required` | `bool` | `false` | Sets `required` + `aria-required`. |
| `Invalid` | `bool` | `false` | Error state (`aria-invalid`, error styling). |
| `HelpText` | `string?` | `null` | Hint, linked via `aria-describedby`. |
| `ErrorText` | `string?` | `null` | Error message (shown when `Invalid`), `role="alert"`. |
| `Id` | `string?` | `null` | Input id; auto-generated when null. |
| `AdditionalAttributes` | `IReadOnlyDictionary<string, object>?` | `null` | Splat onto `<input>`. |

```csharp
public enum InputType { Text, Email, Password, Search, Tel, Url, Number }
public enum InputSize { Sm, Md }
```

### Variants & states

default · `:focus-visible` · `disabled` · `readonly` · `invalid`. Sizes `Sm`/`Md`.

### CSS classes

`.field` · `.field--invalid` · `.field--disabled` · `.field__label` ·
`.field__control` · `.field__input` · `.field__input--sm` · `.field__help` ·
`.field__error`.

### Tokens

- Input: `--color-surface` (bg), `--color-border` (border), `--color-text`;
  placeholder `--color-text-subtle`; `--radius-md`; padding `--space-2`/`--space-3`.
- Focus: border `--color-focus-ring` + `--shadow-focus`.
- Invalid: border/text `--color-danger`; error text `--color-danger`.
- Help text: `--font-size-sm`, `--color-text-muted`.

### Accessibility

- `<label for>` references the input `id` (generate a stable id when `Id` is null).
- `aria-invalid="true"` when `Invalid`; `aria-required="true"` when `Required`.
- `aria-describedby` links the input to `HelpText` and (when shown) `ErrorText`
  element ids. `ErrorText` container uses `role="alert"`.
- Never use placeholder as the only label.

---

## 4. Badge

**Location:** `Shared/Components/Badge/Badge.razor` (+ `.razor.css`)
**Root element:** `<span>`.

### Parameters

| Name | Type | Default | Description |
|---|---|---|---|
| `Variant` | `BadgeVariant` | `Neutral` | Semantic color. |
| `Appearance` | `BadgeAppearance` | `Soft` | Fill style. |
| `Size` | `BadgeSize` | `Md` | Badge size. |
| `Dot` | `bool` | `false` | Leading status dot (decorative, `aria-hidden`). |
| `ChildContent` | `RenderFragment?` | `null` | Badge text. |
| `AdditionalAttributes` | `IReadOnlyDictionary<string, object>?` | `null` | Splat onto `<span>`. |

```csharp
public enum BadgeVariant { Neutral, Brand, Success, Warning, Danger, Info }
public enum BadgeAppearance { Soft, Solid, Outline }
public enum BadgeSize { Sm, Md }
```

### Variants & states

- **Variants:** Neutral, Brand, Success, Warning, Danger, Info.
- **Appearance:** `Soft` (tint bg + colored text), `Solid` (solid bg + inverse
  text), `Outline` (transparent bg + colored border/text).
- Static, non-interactive.

### CSS classes

`.badge` · `.badge--neutral|brand|success|warning|danger|info` ·
`.badge--soft|solid|outline` · `.badge--sm` · `.badge__dot`.

### Tokens

- Soft: `--color-<feedback>-soft` (bg) + `--color-<feedback>` (text); Neutral uses
  `--color-neutral-100`/`--color-neutral-700`; Brand uses
  `--color-brand-50`/`--color-brand-700`.
- Solid: `--color-<feedback>` (bg) + `--color-text-inverse` (text); Brand uses
  `--color-primary`/`--color-on-primary`.
- Outline: transparent bg, `--color-<feedback>` text + border.
- Shape/type: `--radius-pill`; `--font-size-xs`; `--font-weight-medium`;
  padding `--space-1`/`--space-2`.

### Accessibility

- Decorative by default (no role). If the badge is the **only** carrier of a
  status, the author adds an accessible label (visually-hidden text or
  `aria-label`) so it isn't color-only.
- `Dot` is `aria-hidden="true"`.
- Maintain AA contrast for every variant×appearance pairing.

---

## 5. Card

**Location:** `Shared/Components/Card/Card.razor` (+ `.razor.css`)
**Root element:** `<a class="card">` when `Href` is set, else `<article class="card">`.

### Parameters

| Name | Type | Default | Description |
|---|---|---|---|
| `Elevation` | `CardElevation` | `Flat` | `Flat` (border) or `Raised` (shadow). |
| `Padding` | `CardPadding` | `Md` | Inner padding scale. |
| `Interactive` | `bool` | `false` | Hover/focus affordance (auto-true when `Href` set). |
| `Href` | `string?` | `null` | Makes the whole card a link. |
| `Media` | `RenderFragment?` | `null` | Optional top media slot. |
| `Header` | `RenderFragment?` | `null` | Optional header slot. |
| `ChildContent` | `RenderFragment?` | `null` | Card body. |
| `Footer` | `RenderFragment?` | `null` | Optional footer slot. |
| `AdditionalAttributes` | `IReadOnlyDictionary<string, object>?` | `null` | Splat onto the root. |

```csharp
public enum CardElevation { Flat, Raised }
public enum CardPadding { None, Sm, Md, Lg }
```

### Variants & states

`Flat`/`Raised`; padding `None|Sm|Md|Lg`; when interactive: `:hover` lift +
`:focus-visible`.

### CSS classes

`.card` · `.card--raised` · `.card--interactive` ·
`.card--pad-none|sm|md|lg` · `.card__media` · `.card__header` · `.card__body` ·
`.card__footer`.

### Tokens

- Surface `--color-surface` (raised may use `--color-surface-raised`);
  border `--color-border`; `--radius-lg`.
- Flat → 1px `--color-border`; Raised → `--shadow-sm`, hover `--shadow-md`.
- Padding from `--space-*` (Sm `--space-3`, Md `--space-4`/`--space-5`,
  Lg `--space-6`); section dividers use `--color-border`.
- Interactive transition: `--transition-base` + `--ease-standard`.

### Accessibility

- Use `<article>` for standalone content; `<a>` for a link card (entire card
  clickable, keyboard focusable, `:focus-visible` ring).
- Don't nest interactive elements inside a link card (no link-in-link).
- `Media` images require meaningful `alt` (author-supplied). Heading levels inside
  are the author's responsibility (keep document order correct).

---

## 6. DataGrid

**Location:** `Shared/Components/DataGrid/DataGrid.razor` (+ `.razor.css`)
**Generic:** `@typeparam TItem`.
**Root element:** scrollable region wrapping a native `<table>`.

### Parameters

| Name | Type | Default | Description |
|---|---|---|---|
| `Items` | `IReadOnlyList<TItem>?` | `null` | Row data. Null/empty → `EmptyContent`. |
| `Columns` | `IReadOnlyList<DataGridColumn<TItem>>` | required | Column definitions. |
| `Caption` | `string?` | `null` | Accessible table name (`<caption>`). |
| `CaptionHidden` | `bool` | `false` | Visually hide the caption (keep for SR). |
| `Striped` | `bool` | `true` | Zebra rows. |
| `Dense` | `bool` | `false` | Tighter row padding. |
| `RowKey` | `Func<TItem, object>?` | `null` | Stable `@key` selector for rows. |
| `EmptyContent` | `RenderFragment?` | `null` | Shown when there are no rows. |
| `AdditionalAttributes` | `IReadOnlyDictionary<string, object>?` | `null` | Splat onto the region. |

Supporting column type (declare alongside the component):

```csharp
public sealed class DataGridColumn<TItem>
{
    public required string Header { get; init; }
    /// Simple text cell. Provide this OR Cell.
    public Func<TItem, string?>? CellText { get; init; }
    /// Rich cell. Takes precedence over CellText when set.
    public RenderFragment<TItem>? Cell { get; init; }
    public ColumnAlign Align { get; init; } = ColumnAlign.Start;
    /// Render this column's cell as a row header (<th scope="row">).
    public bool IsRowHeader { get; init; }
    public string? Width { get; init; }
}

public enum ColumnAlign { Start, Center, End }
```

### Variants & states

Normal table; `Striped`; `Dense`; **empty** state via `EmptyContent` (fallback:
a muted "No data" row). Loading/error are the **page's** responsibility (e.g. the
Data page), not the grid's.

### CSS classes

`.grid` (region) · `.grid__table` · `.grid__caption` · `.grid__head` ·
`.grid__row` · `.grid__cell` · `.grid__cell--header` · `.grid__cell--rowheader` ·
`.grid__cell--center` · `.grid__cell--end` · `.grid--striped` · `.grid--dense` ·
`.grid__empty`.

### Tokens

- Borders `--color-border`; header bg `--color-surface-sunken`; header text
  `--color-text-muted` + `--font-weight-semibold`.
- Stripe `--color-neutral-50`; body text `--color-text`; `--font-size-sm`.
- Cell padding `--space-2`/`--space-3` (Dense → `--space-1`/`--space-2`);
  region `--radius-lg` + 1px `--color-border`.

### Accessibility

- Native `<table>` with `<thead>`/`<tbody>`.
- Column headers `<th scope="col">`; cells of an `IsRowHeader` column render
  `<th scope="row">`.
- `<caption>` always rendered for the accessible name; when `CaptionHidden`, add
  `.visually-hidden` (do not drop it).
- The scroll region is keyboard-scrollable: `tabindex="0"`,
  `role="region"`, and `aria-label` (falls back to `Caption`).
- No meaning by color alone; alignment is visual only.

---

## 7. Modal

**Location:** `Shared/Components/Modal/Modal.razor` (+ `.razor.css`)
**Root element:** backdrop `<div>` + dialog `<div role="dialog">` (rendered only
when open).

### Parameters

| Name | Type | Default | Description |
|---|---|---|---|
| `Open` | `bool` | `false` | Visibility (supports `@bind-Open`). |
| `OpenChanged` | `EventCallback<bool>` | — | Change callback for binding. |
| `Title` | `string?` | `null` | Dialog title; provides `aria-labelledby`. |
| `Size` | `ModalSize` | `Md` | Dialog width. |
| `ShowCloseButton` | `bool` | `true` | Show the header close (✕) button. |
| `CloseOnBackdrop` | `bool` | `true` | Click on scrim closes. |
| `CloseOnEsc` | `bool` | `true` | `Escape` closes. |
| `ChildContent` | `RenderFragment?` | `null` | Dialog body. |
| `Footer` | `RenderFragment?` | `null` | Footer/action slot. |
| `OnClose` | `EventCallback` | — | Raised after the modal closes. |
| `AdditionalAttributes` | `IReadOnlyDictionary<string, object>?` | `null` | Splat onto the dialog. |

```csharp
public enum ModalSize { Sm, Md, Lg }
```

### Variants & states

Sizes `Sm|Md|Lg`; `open`/`closed` (with backdrop + dialog enter/exit transition,
motion-safe).

### CSS classes

`.modal-backdrop` · `.modal-backdrop--open` · `.modal` · `.modal--sm|md|lg` ·
`.modal__header` · `.modal__title` · `.modal__close` · `.modal__body` ·
`.modal__footer`.

### Tokens

- Scrim `--color-overlay`; dialog `--color-surface`; `--radius-lg`;
  `--shadow-lg`; padding `--space-4`/`--space-5`; `--z-modal` (scrim `--z-overlay`).
- Title `--font-size-lg`/`--font-weight-semibold`; transitions `--transition-base`
  + `--ease-emphasized`.

### Accessibility (strict)

- Dialog: `role="dialog"`, `aria-modal="true"`.
- Labelled by the `Title` element id via `aria-labelledby` (or `aria-label` when
  no title).
- **Focus management:** on open, move focus into the dialog (close button or first
  focusable); **trap** Tab/Shift+Tab within the dialog; on close, **restore** focus
  to the element that had it before opening. (A small JS interop module or
  `ElementReference.FocusAsync` is acceptable.)
- `Escape` closes when `CloseOnEsc`; backdrop click closes when `CloseOnBackdrop`
  (clicks inside the dialog must not close).
- Close button has `aria-label="Close"`.
- Prevent background body scroll while open; background content is inert to AT
  (e.g. `inert`/`aria-hidden` on the app root) — document the approach used.

---

## 8. Integration checklist (for the Gallery / page authors)

- Add `@using moon_blazor_showcase.Components` where components are consumed.
- Drive every component through its enums/states from this contract.
- The Gallery must show **all** variants and states of each component.
- Keep a correct heading order on each page; one `<h1>` per page (the layout's
  `FocusOnNavigate` targets `h1`).
