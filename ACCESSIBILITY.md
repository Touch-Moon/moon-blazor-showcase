# ACCESSIBILITY.md

The accessibility checklist **every component and page in moon-blazor-showcase
must pass** before it is considered done. The target is **WCAG 2.2 Level AA**.
This file is normative: it complements the per-component accessibility rules in
[`COMPONENT-CONTRACT.md`](./COMPONENT-CONTRACT.md) and the
[Definition of done](#definition-of-done) at the end is the gate for merging any
UI work.

> **Honesty note.** These are the standards this self-initiated proof holds
> itself to and that the code is written against. Treat the checkboxes as
> "verified by build + manual review here," not as a formal third-party audit or
> certification.

---

## How to use this file

1. While building, follow the component rules in `COMPONENT-CONTRACT.md` §0.6 and
   each component section.
2. Before opening/merging, walk the [Per-component](#per-component-checklist) and
   [Per-page](#per-page-checklist) checklists for what you touched.
3. Run the [verification passes](#verification-passes) (keyboard, zoom, reduced
   motion, screen reader spot-check).
4. Confirm the [Definition of done](#definition-of-done).

---

## 1. Perceivable

- [ ] **Text alternatives (1.1.1).** Every meaningful image/icon has a
      descriptive `alt` (or `aria-label`). Purely decorative graphics use
      `alt=""` or `aria-hidden="true"` (e.g. the brand mark, badge dot, button
      spinner, loading spinner).
- [ ] **Info & relationships (1.3.1).** Structure is conveyed semantically:
      real headings (`<h1>`–`<h6>`), lists (`<ul>`/`<ol>`), `<table>` with
      `<caption>`, `<thead>`, and `<th scope="col|row">`, `<label for>` tied to
      every input. ARIA only fills genuine gaps in native semantics.
- [ ] **Meaningful sequence (1.3.2).** DOM order matches reading order; nothing
      relies on CSS positioning to make sense.
- [ ] **Identify input purpose (1.3.5).** Inputs that collect known user data set
      an appropriate `type` and `autocomplete` where applicable.
- [ ] **Use of color (1.4.1).** Color is never the *only* signal. Status,
      validity, active nav item, and required fields are paired with text, icon,
      shape, or `aria-current` (e.g. invalid inputs show `ErrorText`, not just a
      red border).
- [ ] **Contrast — text (1.4.3).** Normal text ≥ **4.5:1**, large text (≥ 24px,
      or ≥ 19px bold) ≥ **3:1**. The semantic tokens are chosen to comply; keep
      the specified token pairings and don't invent new color combinations.
- [ ] **Resize / reflow (1.4.4, 1.4.10).** Usable and readable at **200% zoom**
      and at a **320px**-wide viewport with no horizontal scrolling or clipped
      content; layout reflows to a single column.
- [ ] **Non-text contrast (1.4.11).** UI boundaries and states — input borders,
      buttons, focus rings, the active nav indicator — meet **≥ 3:1** against
      their adjacent colors.
- [ ] **Text spacing (1.4.12).** No loss of content when users override line
      height/letter/word spacing. Avoid fixed-height text containers.
- [ ] **Content on hover/focus (1.4.13).** Anything revealed on hover/focus
      (tooltips, popovers) is dismissable, hoverable, and persistent.

## 2. Operable

- [ ] **Keyboard (2.1.1).** Every interactive control is reachable and fully
      operable by keyboard alone — Tab/Shift+Tab to move, Enter/Space to
      activate, Esc to dismiss. No mouse-only behavior.
- [ ] **No keyboard trap (2.1.2).** Focus can always move away from a control.
      The Modal is the *only* intentional trap, and Esc / close always releases
      it.
- [ ] **Skip link / bypass blocks (2.4.1).** The "Skip to main content" link is
      the first focusable element and moves focus to `#main-content`.
- [ ] **Page titled (2.4.2).** Each route sets a meaningful `<PageTitle>`
      (including the 404/not-found view).
- [ ] **Focus order (2.4.3).** Tab order follows a logical, predictable sequence
      that matches the visual layout.
- [ ] **Link purpose (2.4.4).** Link text makes sense on its own (no bare "click
      here"); link-card targets have an accessible name.
- [ ] **Multiple ways / headings & labels (2.4.5, 2.4.6).** Section headings and
      control labels are descriptive. Exactly **one `<h1>` per page**, no skipped
      heading levels (the layout's `FocusOnNavigate` targets the page `<h1>`).
- [ ] **Focus visible (2.4.7).** A clear `:focus-visible` ring shows on every
      focusable element. Never remove an outline without a token-based
      replacement of equal or better visibility.
- [ ] **Focus not obscured (2.4.11).** The focused element is never fully hidden
      behind sticky headers, footers, or overlays.
- [ ] **Pointer gestures & target size (2.5.1, 2.5.8).** No path-based or
      multipoint gesture is required. Interactive targets are at least **24×24
      CSS px** (prefer ~44px for primary touch targets).
- [ ] **Motion (2.3.3 / reduced motion).** Honor `prefers-reduced-motion`:
      non-essential animation (spinners, modal transitions, hover lifts) is
      reduced or removed. Nothing flashes more than 3×/second.

## 3. Understandable

- [ ] **Language (3.1.1).** The document declares `lang` (`<html lang="en">`).
- [ ] **On focus / on input (3.2.1, 3.2.2).** Focusing or changing a control does
      not cause an unexpected context change (no surprise navigation or
      auto-submit).
- [ ] **Consistent navigation & identification (3.2.3, 3.2.4).** Nav and
      repeated components behave and are labelled consistently across pages.
- [ ] **Error identification & suggestion (3.3.1, 3.3.3).** Form errors are
      announced in text (`role="alert"` / `aria-live`), identify the field, and
      describe how to fix it — not color alone.
- [ ] **Labels & instructions (3.3.2).** Every input has a persistent visible
      `<label>`; placeholder text is never the only label. Required fields are
      marked in text plus `aria-required`.
- [ ] **Status messages (4.1.3).** Loading/success/error/empty states are exposed
      to assistive tech via `aria-live` / `role="status"` / `role="alert"`
      without moving focus (e.g. the Data page and the app loading shell).

## 4. Robust

- [ ] **Parsing / valid markup (4.1.1).** Markup is well-formed: unique `id`s,
      correctly nested elements, no duplicate attributes. `dotnet build` is clean.
- [ ] **Name, role, value (4.1.2).** Every custom control exposes an accessible
      name, a correct role, and current state/value to AT (e.g. Modal
      `role="dialog"` + `aria-modal` + `aria-labelledby`; Button `aria-busy`
      while loading; nav `aria-current="page"`).
- [ ] **Native first.** Prefer real elements (`<button>`, `<a href>`, `<input>`,
      `<table>`) over `div`+ARIA reconstructions.

---

## Per-component checklist

Each row distills the component's accessibility contract. Verify the relevant row
for anything you change.

| Component | Must pass |
|---|---|
| **Button** | Native `<button>`; Enter/Space activate; `disabled` attr when disabled; `Loading` sets `aria-busy="true"` and is non-interactive with `aria-hidden` spinner; icon-only usage requires an `aria-label`; `:focus-visible` ring. |
| **Input** | `<label for>` ↔ input `id` (auto-generated if none); `aria-invalid` when invalid, `aria-required` when required; `aria-describedby` links help and error text; error container `role="alert"`; placeholder is never the sole label. |
| **Badge** | Decorative by default; when it is the *only* status carrier it gets a visually-hidden label or `aria-label` (never color-only); `Dot` is `aria-hidden`; every variant×appearance meets AA contrast. |
| **Card** | `<article>` for content, `<a>` for a link card (whole card focusable, `:focus-visible`); no interactive elements nested inside a link card; media images need meaningful `alt`; heading order preserved. |
| **DataGrid** | Native `<table>` with `<thead>`/`<tbody>`; `<th scope="col">` headers and `scope="row">` row headers; `<caption>` always present (visually hidden when requested, never dropped); scroll region is `tabindex="0"`, `role="region"`, `aria-label`; no meaning by color/alignment alone. |
| **Modal** | `role="dialog"` + `aria-modal="true"`; labelled by title (`aria-labelledby`) or `aria-label`; focus moves in on open, is **trapped**, and is **restored** to the trigger on close; Esc and backdrop close (per options); close button `aria-label="Close"`; background made inert / non-scrollable while open. |

---

## Per-page checklist

- [ ] Exactly one `<h1>`; heading levels descend without gaps.
- [ ] Landmarks present and correct: `<header>`, primary `<nav aria-label>`,
      `<main id="main-content" tabindex="-1">`, `<footer>`.
- [ ] Skip link works and lands on `<main>`; `FocusOnNavigate` moves focus to the
      `<h1>` on route change.
- [ ] `<PageTitle>` is meaningful and unique to the route.
- [ ] Active nav item carries `aria-current="page"` (and a non-color indicator).
- [ ] All page imagery has correct `alt`; decorative imagery is hidden from AT.
- [ ] Asynchronous content (Data page) announces loading/error/empty via
      `aria-live` and offers a keyboard-operable retry.
- [ ] Full keyboard walkthrough of the page reaches every control in a logical
      order with a visible focus ring throughout.
- [ ] Page reflows cleanly at 320px width and 200% zoom.

---

## Verification passes

Run these before marking work done:

1. **Keyboard-only.** Unplug the mouse. Tab through the whole page (and any open
   Modal): order is logical, focus is always visible, Esc closes overlays, no
   trap outside the Modal.
2. **Zoom & reflow.** 200% browser zoom and a 320px-wide viewport — no clipping,
   no horizontal scroll, single-column reflow.
3. **Reduced motion.** Enable "reduce motion" at the OS level; confirm spinners,
   modal transitions, and hover lifts are calmed or removed.
4. **Color & contrast.** Spot-check text and UI-boundary contrast against the
   token pairings; confirm no state is signalled by color alone.
5. **Screen-reader spot-check.** With VoiceOver (macOS) or NVDA (Windows),
   confirm headings, landmarks, labels, table headers, dialog name/role, and
   live-region announcements read correctly.

---

## Definition of done

A component or page is **not done** until:

- [ ] All applicable items in §§1–4 (POUR) pass.
- [ ] The relevant [per-component](#per-component-checklist) and
      [per-page](#per-page-checklist) rows pass.
- [ ] The [verification passes](#verification-passes) were run, keyboard and
      reduced-motion at minimum.
- [ ] `dotnet build` is clean (no warnings introduced) and markup is valid with
      unique `id`s.
- [ ] No regression to the global focus ring, skip link, or `prefers-reduced-motion`
      handling.
