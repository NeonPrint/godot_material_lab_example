# godot_material_lab_example

Interactive Godot 4.7 example project showcasing procedural UI materials and `canvas_item` shaders built with [ui_material.gd](https://github.com/NeonPrint/ui_material.gd.git).

The core concepts and showcase structure are inspired by Epic Games' [UI Material Lab](https://www.fab.com/listings/69680f34-e5d2-44e6-b023-f054bbf629eb).

## Getting Started

This repository includes `addons/ui_material` as a Git submodule. Clone it with `--recurse-submodules` so the shader library is downloaded automatically:

```bash
git clone --recurse-submodules https://github.com/NeonPrint/godot_material_lab_example.git
```

If you already cloned the repository without `--recurse-submodules`, initialize the submodule before opening the project in Godot:

```bash
git submodule update --init --recursive
```

Then open `project.godot` in Godot 4.7 and run the main scene (`res://example/sences/main.tscn`).

## Included Examples

The showcase covers interactive pages under `example/sences/pages/`:

- **Applications** — styled buttons and inventory slot UI components
- **Gradients** — remappable and stepped gradients
- **Masks** — procedural masking helpers
- **Patterns** — procedural repeating patterns
- **SDFs** — 2D signed distance shapes and operations
- **Time** — time-driven animations and ping-pong helpers
- **Transforms** — UV transforms and aspect-ratio utilities
- **Utilities** — easing curves, pixelation, noise/random, and weighted corners
- **UV Distortions** — procedural UV distortion effects

## Updating the Addon Submodule

To pull the latest commits from `ui_material.gd` into `addons/ui_material`:

```bash
git submodule update --remote addons/ui_material
```

## Credits

- [UI Material Lab](https://www.fab.com/listings/69680f34-e5d2-44e6-b023-f054bbf629eb) by Epic Games — original concept and design inspiration.
- [Kenney](https://www.kenney.nl) — CC0 asset packs used for example textures in `textures/` (see [textures/LICENSE_KENNEY_CC0.txt](textures/LICENSE_KENNEY_CC0.txt)).
