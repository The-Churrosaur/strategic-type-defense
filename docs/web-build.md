# Web builds

The [Web preset](../export_presets.cfg) exports selected resources and their dependencies. It explicitly selects the main menu, score tracker, and base wave generator. Add scripts referenced only from code when the pack check reports that they are missing. Add any new scenes loaded only by a constructed path to the preset. The single-threaded build runs on static hosting without cross-origin isolation headers.

For a local release build, install the matching Godot 4.6.2 export templates under **Editor → Manage Export Templates**. From the project directory, run the following with `godot` pointing to the standard Godot 4.6.2 editor executable.

```sh
mkdir -p builds/web
godot --headless --path . --import
godot --headless --path . --export-release Web builds/web/index.html
python -m http.server 8000 --directory builds/web
```

Open `http://localhost:8000`. Check that Start focuses the typing box and that Space and Enter both fire in the browser. Keep the exported HTML, JavaScript, WebAssembly, and game data together in the same directory.

The [GitHub Actions workflow](../.github/workflows/pages.yml) builds pull requests targeting `main` and publishes successful builds from `main` to [GitHub Pages](https://the-churrosaur.github.io/strategic-type-defense/). Before publishing, it opens both game modes from the exported pack in an empty directory and checks that each spawns an enemy. The workflow can also be run manually from `main`. The repository's **Settings → Pages → Source** must be set to **GitHub Actions**.
