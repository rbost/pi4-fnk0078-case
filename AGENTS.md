# AGENTS.md — rpi4-freenove-case

Parametric OpenSCAD reproduction of a Printables case (model 768496) for a Raspberry Pi 4B + Freenove FNK0078 7" DSI touchscreen, with one modification to the source model (the front bezel clips to the back plate instead of screwing on) plus one addition: an optional rear pod for the Pi (docs/SPEC.md §8).

## Read first

- `docs/SPEC.md` is the single source of truth: source model, measurement plan, the one allowed modification, and the verification workflow. Implement it; never contradict it silently.
- If reality disagrees with the spec (measured mesh ≠ spec number), **stop and report**. Do not silently bend geometry to fit.
- If `docs/SPEC.md` is missing or out of date, ask. Do not reconstruct the design from memory.

## Hard rules

1. **Reproduce, don't redesign.** The goal is the source model's geometry, rebuilt parametrically. The **only** functional change is the front-to-back joint: printed clips replace the 4 × M2.5 × 20 fasteners. Everything else, and above all the back-plate Pi cutout, is copied as-is. No "improvements", no re-centering, no resizing. The rear pod (SPEC §8) is a separate user-approved addition beyond the source model; within the two case parts, the clip joint remains the only functional change.
2. **One file, no external libraries.** All geometry lives in `src/case.scad`, self-contained, targeting OpenSCAD 2021.01 or newer.
3. **No magic numbers.** Every dimension derives from a named variable in the shared parameter block, with a comment stating how it was measured. Never inline a number.
4. **Never invent dimensions.** Every number comes from the source 3MF, the official hardware docs (Pi 4B datasheet RP-008341-DS-1, Figure 1; Freenove tutorial PDF), or the user's calipers. If a dimension can't be measured confidently from the mesh, STOP and ask. Nothing gets printed against a guessed number.
5. **Respect the source license.** The downloaded 3MF lives in `reference/` (gitignored) and is third-party. The derived `case.scad` stays private unless the Printables license clearly permits remix publication; that is the user's decision, not yours.

## Workflow

- Get the mesh: download the 3MF from the URL in the spec; `import()` it directly (lib3mf build), or unzip it and parse `3D/3dmodel.model` with a small Python script, or export objects as STLs via PrusaSlicer.
- Measure first, build second: identify the objects, record envelope, walls, pockets, cutouts, bosses and hole positions as parameters before writing any constructive geometry.
- Rebuild: modules `front()`, `backPlate()`, `coupon()`, `pod()`, `foot()`; export one part at a time via `-D part=front|backplate|coupon|pod|stand` (`print` lays out all parts on the bed), e.g. `openscad -o stl/front.stl -D part="front" --render src/case.scad`.
- Modify only the joint: clips per spec §2 (arm 1.0–1.2 mm, hook 0.8–1.0 mm, chamfered lead-ins, 0.15–0.2 mm clearance, one pry notch, arms printed vertical); remove the old fastener features completely, no stray holes or thin walls.

## Verification before declaring done

- Overlay verification against the imported source mesh was done during the rebuild (the temporary debug overlay has since been removed); key dimensions within ±0.2 mm, every intentional deviation listed.
- Pi cutout identical to source; screen pocket and port cutouts match source and hardware layouts; clips deflect < 1 mm, engagement 0.8–1.0 mm.
- Full-fidelity render (`--render`, not preview F5) for every exported STL, with **no manifold/warning output**.
- Run the checklist in `docs/SPEC.md` §4 and report each item as pass/fail; list anything you could not verify and why.

## Repo hygiene

- `reference/` (downloaded reference documents and third-party model), render PNGs, caches and `tmp/` are git-ignored. STLs in `stl/` are re-exported and committed whenever the geometry changes.
- Temporary files (temporary outputs, scripts, images, etc) go in `tmp/` at the repo root — create the directory if it does not exist. Never put temporary files outside the workdir.
- Do not edit `docs/SPEC.md` to match geometry you already wrote; spec changes are design decisions — propose them to the user instead.
- Keep `README.md` (print settings, hardware list, assembly order) in sync with the geometry.

## Definition of done

1. Source mesh measured and parameters recorded. 2. All parts rebuilt and modified per spec. 3. Overlay and checklist pass. 4. STLs and coupon re-exported clean. 5. A short summary of what changed, what was measured, and what was verified.

## Agent Tooling Conventions

When working in this repo, agents must follow these tooling rules:

1. **Prefer `read_file` over `bash`.** Always use the `read_file` tool to inspect files. Never use `cat`, `head`, `tail`, or any shell command whose purpose is to read file contents.
2. **Avoid redirections.** Do not use `>`, `>>`, `<`, `<<`, `|`, `;`, `&&`, `||`, or backticks in shell commands unless absolutely unavoidable. Always prefer the `write_file` and `edit` tools for creating and modifying files.
3. **Use bash only when necessary.** The only cases where bash is appropriate are:
   - Docker commands (`docker compose ...`, `docker build ...`)
   - Git operations (`git commit`, `git push`, etc.)
   - Running tests or linters that must execute in a container
   - Commands that have no file-system alternative (e.g., `gh` CLI for GitHub API calls)
4. **Never use bash to read files.** Even simple checks like `grep` should be done with the dedicated `grep` tool, and file contents should always be read with `read_file`.
5. **Never create or modify files with scripts.** Do not use `python3`, `perl`,
   `awk`, `sed -i`, `ruby`, `node`, or any other interpreter to write, rewrite,
   or patch files — not even for "small" batch replacements. All file creation and
   modification goes through the `write_file` and `edit` tools only, one change
   at a time. Scripts may only be *run* when they are the project's own toolchain
   (e.g. `openscad`) or when *reading* build outputs for verification (e.g.
   parsing an exported STL) — never to modify repo files. If a change touches
   many lines, make several `edit` calls instead of one script.
