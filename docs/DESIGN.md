# Website design reference

How the public site applies the shared [Poolser brand guide](brand/BRAND.md). Keep this file up to date in the same change as any visual or interaction change.

## Palette and type

- `assets/site.css` defines the light and dark palettes as custom properties copied from `brand/colors.json` (`popover` → `--canvas`, `card` → `--card`, `primaryText` → `--ink`, `secondaryText` → `--ink-2`, `fees` → `--fees`, `barToday` → `--today`, `inRange`/`outOfRange` tints). Appearance follows `prefers-color-scheme`.
- Jade marks earnings and supported states. Blue marks focus. Muted rose is reserved for attention and is not used for decoration.
- Headings and figures use `"Avenir Next", Avenir, system-ui, sans-serif` at weight 600 with tabular digits (`.num`). Body text and controls use the system face. Code and addresses use the system monospace stack. No web fonts are downloaded.
- 8-point spacing, 20 px card corners, hairline borders and capsule buttons.

## Soft Crest

- Each page starts with the crest: the native outline `M1 0H.75C.57 0 .54 .89 .39 .82C.14 .53 .11 .98 0 .96V0Z` stretched across the page top, filled with the icon gradient (`#2E82F0` → `#30B8A6` → `#59CC6B`) and a soft white rim. It is `aria-hidden` and has `pointer-events: none`.
- The eyes are `assets/eyes.webp`, a crop of the original `brand/PoolserCharacter.png` (700 × 416 at +160 +306, the same eye region the web app uses, with each eye masked by its ellipse). Never redraw, mirror or recolor them.
- Text starts below the crest's lowest point so copy never sits on the gradient.

## Motion

- The eyes peek in once (about 1.5 seconds) on page load, then blink every 5 to 12 seconds while the page is visible. Blinks stop when the tab is hidden.
- With reduced motion, the eyes only fade in over 0.15 seconds and never blink.
- Nothing else animates. Screenshots and copy appear immediately.

## Content rules

- Screenshots are native captures with fictional wallets. Light captures swap to dark ones through `<picture>` sources where both exist. Every image has alt text that states the figures it shows.
- Mac, iPhone and iPad downloads use the shared App Store listing. Label the download in the mobile section for iPhone and iPad, and keep Mac setup instructions clearly labelled.
- The landing page pairs the App Store download with a secondary Open web app button. The footer on the landing, support and privacy pages uses the same label and destination at app.poolser.app.
- Copy follows the native marketing guide: sentence case, US spelling, no em or en dashes, no exclamation marks, no stock phrases, and only claims the apps implement. `scripts/check.sh` enforces the mechanical parts.
- Every page keeps the Uniswap non-affiliation statement in the footer.

## Accessibility

- One `h1` per page, a skip link, landmarks with labelled navigation, and `aria-current` on the active page.
- Focus is shown with a 3 px blue outline. Buttons and links are at least 44 px tall where they are primary actions.
- Tables use header cells for networks and versions; support status is written as text.
- Layouts collapse to one column under 900 px and remain usable at 320 px.
