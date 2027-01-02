# Takwa Design System 2.1 — Icon-Derived Palette & Motion

**Status:** proposal · awaiting approval before implementation
**Supersedes:** v2.0 (midnight-blue palette) — v2.1 derives every color from the 3D icons and ships **two complete themes**
**Prototype:** `docs/design-proposal/index.html` (live, with light/dark toggle + theme-aware demo shell)

---

## 1. The insight

I sampled all 13 SalahIcons 3D renders pixel-by-pixel (quantized, hue-binned).
The icons are not "gold and teal" — they are:

| Measured color | Share / hue | Role in the icons |
|---|---|---|
| Ivory `#F8F6F0` | ~60% of pixels | icon bodies, highlights |
| Sage `#89AF95` | dominant saturated hue, 120–160° | main green accents |
| Mint `#C5E5CC` | light green | soft fills |
| Forest `#425F48`→`#2F5D47` | deepest green | outlines, depth |
| Sand `#EACBAA` | warm 20–40° accents | details (giving-salam) |
| Ink `#101B15` | softened black | fine detail |

The old palette (midnight `#04011E` + metallic gold `#C8A96E` + cyan-teal `#3AAFA9`)
fought the icons: cyan-teal is a different hue family than the icons' sage green,
and metallic gold reads heavier than their matte sand. **v2.1 makes the icons' own
colors the palette.**

---

## 2. The palette — two themes, one ramp

Icon-derived ramps stay constant; semantic roles flip per theme.

| Token | Dark (forest-night) | Light (porcelain) |
|---|---|---|
| background | `#0A120E` | `#F6F4EE` |
| card | `rgba(19,32,25,.74)` glass | `#FFFFFF` |
| text | `#F2F5F1` | `#14241C` |
| primary | sage `#A8CDB4` (on: `#0B1512`) | forest `#2F5D47` (on: `#F8F6F0`) |
| accent | sand `#E8C79A` (on: `#2A1F0E`) | bronze `#8A6E3F` (on: `#FDF6EA`) |
| border | sage 22% | forest 16% |

**Contrast (WCAG math, verified):** dark text/bg 17.3:1 · sage on dark card 9.5:1 ·
ink on sage buttons 10.7:1 · light text/bg 14.7:1 · forest on white 7.6:1 ·
bronze on white 4.8:1. All AA.

**Mesh backgrounds** are built from the same hues (dark: sage/sand radials at 8–16%;
light: 20–22%), so even the ambient glow belongs to the icon family.

---

## 3. Proposal 01 — `IconWell` tinted with icon colors

| Token | Value |
|---|---|
| Sizes | 40 · 48 · 56 · 64 · 72 |
| Radius | 16 (`AppRadius.md`) · 20 (`AppRadius.xl`) hero |
| Tints | `sage` · `sand` · `mint` · `ivory` — 145° gradients, 24–40% → 7–16% |
| Border | 1px tint at 40% |
| Glow | `0 6px 18px -6px` tint at 32–40% (new `AppShadows.iconWellGlow`) |
| Press | `scale(.94)` · 180ms · tactile |

Tint→feature mapping: sage = prayer/time · sand = Quran/recitation · mint = dhikr/charity · ivory = qibla/utility.

**Flutter sketch** (`packages/takwa_ui/lib/src/widgets/display/icon_well.dart`):

```dart
enum IconWellTint { sage, sand, mint, ivory }

class IconWell extends StatelessWidget {
  const IconWell({super.key, required this.icon, this.tint = IconWellTint.sage,
    this.size = IconWellSize.md, this.onTap});
  // Container: tint.gradientOf(context.colors) + Border.all(tint.borderOf(colors))
  // + boxShadow: AppShadows.iconWellGlow(tint) · Padding 24% · press via _TactileScale
}
```

**Web** (`apps/web/src/components/common/IconWell.tsx`): same values as CSS vars
(`--well-sage`, `--well-sand`, `--well-border-sage`, `--well-glow-sage`, …), props
`size`/`tint`. Both themes included.

---

## 4. Proposal 02 — Motion vocabulary (unchanged from v2.0, verified in both themes)

| Token | Value | Use |
|---|---|---|
| `reveal` | 480ms · easeOutCubic · 24px rise | viewport entrances |
| `stagger` | 60ms × index | lists/grids |
| `pageExit` | 180ms · easeInOutCubic | outgoing page |
| `pageEnter` | 420ms · easeOutCubic · +80ms | incoming page |
| `navSlide` | 280ms · easeOutBack | nav pill, tab indicator |

- **Flutter:** `FadeThroughTransitions` wired into `AppTheme.light()/dark()`
  `pageTransitionsTheme`; `RevealOnScroll` widget; `prefersReducedMotion` respected.
- **Web:** `.reveal` / `.page-exit` / `.page-enter` CSS + View Transitions API
  (or GSAP, already a dep) on Next.js route changes; `prefers-reduced-motion` collapses all.

---

## 5. Proposal 03 — `NavPillScaffold`

Bottom nav: sliding pill (280ms tactile) behind the active tab; active IconWell
lifts, scales 1.18, gains glow. One widget in `takwa_ui`, mirrored on web.

---

## 6. Implementation plan

| # | Where | Change |
|---|---|---|
| 1 | `takwa_ui` | `AppPalette`: add icon ramp (ivory/mint/sage/forest/sand/bronze/ink) |
| 2 | `takwa_ui` | `AppColorsExtension`: add `iconWell*` roles + dark/light re-mapping (bg `#0A120E` / `#F6F4EE`, …) |
| 3 | `takwa_ui` | `IconWell`, `RevealOnScroll`, `NavPillScaffold`; export |
| 4 | `takwa_ui` | `AppMotion`: `reveal`, `stagger`, `pageExit`, `pageEnter`, `navSlide`; `FadeThroughTransitions` in `AppTheme` |
| 5 | `apps/mobile` | shell + home/qada/sadaqah lists adopt the new widgets; audit raw icons → `IconWell` |
| 6 | `apps/web` | `IconWell.tsx`, `[data-theme='light']` token block in `globals.css`, `.reveal`/page CSS, view-transition hook |
| 7 | both | reduced-motion audit; `DesignSystemShowcase` gains “Palette & IconWell” section |

Pure additions to existing tokens; ~2–3 sessions.

---

## 7. Prototype map

- **Palette section** — the measured swatches, both theme cards, old→new comparison.
- **Icons section** — before/after, anatomy, 4 tints, 5 sizes.
- **Motion section** — 3 replayable curves + reveal/transition specs.
- **App demo** — 4-page shell with fade-through + nav pill; **theme toggle re-tokens the whole shell live**.
- **Nav toggles** — theme (persisted) and reduced motion (OS-aware).
