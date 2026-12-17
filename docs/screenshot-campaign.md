# Picell screenshot campaign • Draw, pose, ignite

The first three images should tell a story even when the captions are too small to read. Start with a striking finished sprite, reveal the controls that make a character move, then show a dramatic lighting change. Use a deep midnight background, one bright accent per shot and a consistent headline baseline. Each image must also work alone.

| Shot | Proposed headline | Capture direction |
| --- | --- | --- |
| 1 Drawing | Draw your first dragon | Choose dragon_boss. Zoom until the silhouette fills most of the canvas. Leave a brush and palette visible. Try a full-screen opening with no text against a framed hero with the headline. |
| 2 Rig | Strike a pose | Open the hero rig. Bend one arm and one knee to form a strong diagonal. Use a callout on the selected joint, keeping the face clear. |
| 3 Effects | Light it up | Open dragon_boss again. Keep the framing from shot 1 and capture a visible glow or flame. Pair the original and the result with the duo layout. Use only a visible effect. If the panel obscures the dragon, use the campfire preset instead and show a single frame. |
| 4 Animation | From steps to strides | Use the scout walk cycle. Pause on the widest stride. Magnify the timeline so adjacent poses read as movement. |
| 5 Filters | Go retro | Choose midnight_ramen_shop. Pick a filter that preserves the shop sign and show the changed texture in a close-up. |
| 6 Materials | Build a world | Arrange contrasting tile textures in the generator. Let the tiles occupy most of the frame and retain one row of controls. |
| 7 Export | Ready for your game | Return to the dragon. Show the export sheet with the intended format selected and enough artwork visible to recognize it. |

## Production order

1. Capture the English phone set first. In the existing A/B/C comparison, keep shots 2–7 identical and vary only the opener. Use full-screen art for A, a framed editor for B and a hero crop for C. Imports are shared across variants. Save separate source files before replacing any capture.
2. Review the first three in Search preview at thumbnail size. Give five people three seconds each and ask what the app makes and which feature they remember. Target four correct identifications. If the subject disappears, enlarge it before adding copy.
3. Check the winning layout in Arabic, Japanese and German, then all remaining locales. Shorten translations independently. Review actual app language, fallback sources, clipping and contrast. Recompose tablet and desktop shots around the wide canvas.
4. Test the strongest two openers against the current listing with equal traffic where store experiments are available. Choose install conversion as the primary metric, set a sample target before starting and keep price, icon, other shots and copy fixed. Treat uncertain results as inconclusive.

## Live Flutter capture

The local studio already contains the changes. Git ignores the studio directory, so this document includes a [portable patch](studio-flutter.patch) for another checkout with the same original studio sources. From the repository root run `git apply --check docs/studio-flutter.patch` and then `git apply docs/studio-flutter.patch` only on an unmodified copy.

1. Run `flutter pub get` at the project root. In `studio`, install locked dependencies with `npm ci`.
2. From separate terminals in `studio`, run `npm run app:web` and `npm run dev`. Use http://127.0.0.1:5173. Restart any older Flutter server on port 8787 with the new command.
3. Pick a screenshot, language and format. Under **App screenshot**, click **Capture from Flutter**. Drawing, effects, filters and export accept a bundled design. Rig, animation and materials use their prepared examples.
4. Wait for the design to be visible. Adjust it in the live frame, then select **Use screenshot** or **Replace screenshot**. This saves a PNG locally for the current scene, language and preset. An English import also feeds locales without their own capture. Art-only compositions do not show imported screens.
5. With Flutter still running, run `FLUTTER_CAPTURE=1 npm run test:visual -- flutter.spec.ts` in the studio directory to test the bridge.

The preview creates a separate Flutter session. It does not attach to another tab, load private saved projects or sync edits back to a project. Use it locally with development configuration.

## Featured Picell projects

The current featured artwork supersedes the suggested dragon and shop in the storyboard. Open the layered projects directly with Picell’s project importer or select them in **Capture from Flutter → Picell projects**. Each file uses the JSON .pxv format, a 96 × 96 canvas and four editable illustration layers. The [drawing source](../tool/draw_showcase.mjs) uses hand-authored pixel coordinates and no input images. Running `node tool/draw_showcase.mjs` from the repository root replaces these three projects and their artwork previews. Back up any manual edits first.

| Project | English iPhone captures |
| --- | --- |
| [Pencil Scout](../assets/data/pencil_scout.pxv) | [Drawing](picell-showcase/drawing.png) and [Export](picell-showcase/export.png) |
| [Ember Koi](../assets/data/ember_koi.pxv) | [Effects](picell-showcase/effects.png) |
| [Neon Noodles](../assets/data/neon_noodles.pxv) | [Filters](picell-showcase/filters.png) |

The English iPhone examples are real Flutter captures. They remain labeled as samples so they never replace personal imports. Other devices and languages use the project artwork in the illustrated Drawing, Effects and Filters layouts. Use live capture for localized app screens. The studio overlays are for preview only. To save project edits, open the .pxv in Picell.

After editing a project, rebuild Flutter, run the live tests above, review the *-full.png files under studio/test-results and copy approved captures into docs/picell-showcase using the scene names. Run npm run assets to refresh studio assets.
