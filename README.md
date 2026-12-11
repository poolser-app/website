# Poolser website

The public product website for Poolser: a landing page, support and privacy. It introduces the Mac app and the upcoming iPhone and iPad app with sanitized native captures, links to the Mac App Store and keeps stable support and privacy routes for App Store metadata. Viewing it requires no wallet connection, API key or portfolio data.

The site is not published yet. Hosting and the final domain are tracked in [poolser-app/.github#2](https://github.com/poolser-app/.github/issues/2) and [website#2](https://github.com/poolser-app/website/issues/2).

## Pages

| Route | File |
| --- | --- |
| `/` | `index.html` |
| `/support/` | `support/index.html` |
| `/privacy/` | `privacy/index.html` |
| missing pages | `404.html` (configure the host to serve it with status 404) |

The site is plain static HTML and CSS with one small script for the Soft Crest blink. There is no build step and no dependency. Pages use root-relative URLs, so serve the repository root as the web root.

## Preview

```bash
python3 -m http.server 8080
```

Then open <http://localhost:8080>. Check light and dark appearance, a 320 px wide window, keyboard navigation and reduced motion before review.

## Checks

```bash
./scripts/check.sh
```

The script verifies the pinned brand copies and native captures against their manifests, local links and anchors, page titles, descriptions and image text, the Uniswap disclaimer on every page, that no page loads third-party resources, and the public copy rules (no em or en dashes, stock phrases or exclamation marks).

## Assets and provenance

- `brand/` and `docs/brand/BRAND.md` are unmodified copies from [poolser-app/brand](https://github.com/poolser-app/brand) at the revision in `docs/brand/manifest.json`. `assets/eyes.webp` and `assets/logo-128.webp` are derived from them as recorded in the same manifest.
- `screenshots/` holds WebP conversions of captures rendered by the native apps with fictional demo wallets. `screenshots/manifest.json` records the native revision and source files. Never add real or private portfolio captures.
- `assets/social-preview.png` is rendered by `swift scripts/social-preview.swift` from those files.

To adopt a newer brand revision or new native captures, copy the files, update the manifest hashes and revision, regenerate the social preview if its inputs changed, and run the checks. Implementation guidance is in [docs/DESIGN.md](docs/DESIGN.md).

## Related repositories

- [brand](https://github.com/poolser-app/brand): shared guide, original artwork and color tokens.
- [native](https://github.com/poolser-app/native): Mac/iPhone/iPad apps, native screenshots and the app privacy policy.
- [web](https://github.com/poolser-app/web): the browser application, in development.
