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

Drawing, Effects, Filters and Export use these defaults in the gallery and in **Capture from Flutter**. Personal imports still take priority. The “Rig it. Animate it.” shot uses [FriendlyRobot.pxv](../assets/data/FriendlyRobot.pxv) with its saved 11-bone skeleton in the rig editor. “Bring sprites to life” uses [Stickman Walk](../assets/data/stickman_walk.pxv), an eight-frame loop at 8 fps. [Preview the cycle](picell-showcase/stickman_walk.gif). Materials keeps its specialized scene.

| Project | English Flutter captures |
| --- | --- |
| [Last Train at Dusk](../assets/data/last_train_at_dusk.pxv) | [iPhone](picell-showcase/drawing.png) and [Android](picell-showcase/play/drawing.png) |
| [The Wandering Lighthouse](../assets/data/wandering_lighthouse.pxv) | [macOS](picell-showcase/macos/drawing.png) and [Landscape iPad](picell-showcase/ipad/drawing.png) |

Localized sample layouts use the same artwork based on the app viewport. The universal banner uses a portrait phone viewport. Use live capture for localized app screens. Pencil Scout, Ember Koi and Neon Noodles remain available in the picker.

To refresh the bundled captures, rebuild Flutter and run the live tests above. Review the full-size files in studio/test-results. Copy each approved `<preset>-<scene>-full.png` to `docs/picell-showcase/<preset>/<scene>.png`, omitting the preset folder for iPhone. Run `npm run assets` in studio.

## Clockwork Atelier

Select **Steampunk** in Picell’s theme picker. The motion selector saves the workshop preference immediately. Subtle is the default. Full adds steam, sparks and debris. Static and system reduced motion keep the workshop still. The editor uses a still backdrop in all modes.

In Screenshot Studio, open **Drawing tools → Capture from Flutter**, check **Steampunk** and select a design under **Clockwork Atelier**. This changes the preview without replacing the app’s saved theme. **Use screenshot** saves the result for the selected scene, device and language.

| Preview | Editable project |
| --- | --- |
| [iPhone](picell-showcase/iphone-steampunk.png) and [Android](picell-showcase/play-steampunk.png) | [Steam Robot](../assets/data/steam_robot.pxv) |
| [macOS](picell-showcase/macos-steampunk.png) and [iPad](picell-showcase/ipad-steampunk.png) | [Alchemist Workshop](../assets/data/alchemist_workshop.pxv) |

The [owl](../assets/data/clockwork_owl.pxv), [cat](../assets/data/mechanical_cat.pxv), [airship](../assets/data/brass_airship.pxv), [clock](../assets/data/victorian_clock.pxv) and [gearbox](../assets/data/gearbox.pxv) are available in the same design menu. Each project has three layers per frame and an eight-frame loop at 8 fps. Running `node tool/draw_atelier.mjs` with Node 22 or later regenerates all seven projects and their PNG sprites, overwriting those generated files.
