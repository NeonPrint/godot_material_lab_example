# Contributing to godot_material_lab_example

Thanks for your interest in contributing to `godot_material_lab_example`.

## Commit Messages

All commits must follow [Conventional Commits 1.0.0](docs/Conventional%20Commits.md).

## Working with the Submodule

`addons/ui_material` is managed as a Git submodule pointing to [ui_material.gd](https://github.com/NeonPrint/ui_material.gd.git):

1. Clone with `git clone --recurse-submodules` (or run `git submodule update --init --recursive`) before opening the project in Godot.
2. Submit changes to the shader include library itself in the `ui_material.gd` repository first.
3. After the library changes are pushed, update the submodule pointer in this repository in a dedicated commit (for example, `chore: update ui_material submodule`).
